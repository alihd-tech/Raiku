unit class Agent;

use Agent::Brain;
use Agent::Tools;
use Agent::Workflow;
use Social::Twitter;
use Social::Bluesky;
use Social::Mastodon;
use Storage::Queue;

has Agent::Brain $.brain;
has Agent::Tools $.tools;
has Agent::Workflow $.workflow;
has Storage::Queue $.job-queue;
has $.config;
has $.env;
has $!running = False;

submethod TWEAK {
    # Initialize platform adapters
    my $twitter = %!env<TWITTER_BEARER_TOKEN>
        ?? Social::Twitter.new(:bearer-token(%!env<TWITTER_BEARER_TOKEN>))
        !! Nil;
    my $bluesky = %!env<BLUESKY_HANDLE> && %!env<BLUESKY_APP_PASSWORD>
        ?? Social::Bluesky.new(:handle(%!env<BLUESKY_HANDLE>), :app-password(%!env<BLUESKY_APP_PASSWORD>))
        !! Nil;
    my $mastodon = %!env<MASTODON_ACCESS_TOKEN>
        ?? Social::Mastodon.new(:instance(%!env<MASTODON_INSTANCE>), :access-token(%!env<MASTODON_ACCESS_TOKEN>))
        !! Nil;

    # Build Brain (LLM) and Tools (functions the agent can call)
    $!brain = Agent::Brain.new(:env(%!env));
    $!tools = Agent::Tools.new(:$twitter, :$bluesky, :$mastodon, :$!brain);
    $!workflow = Agent::Workflow.new(:$!brain, :$!tools);
    $!job-queue = Storage::Queue.new(:path('data/jobs.json'));
}

method start {
    $!running = True;
    say "Agent starting...";

    # Main mention loop (every N seconds)
    start {
        while $!running {
            self!handle-mentions;
            sleep %!env<MENTION_CHECK_INTERVAL>.Int // 300;
        }
    }

    # Process scheduled posts from queue
    start {
        while $!running {
            $!job-queue.process-jobs(:&processer);
            sleep 60;  # check every minute
        }
    }

    # Optional: Daily digest workflow scheduled with cron (internal)
    self!schedule-daily-digest;
}

method stop {
    $!running = False;
    $!job-queue.save;
    say "Agent stopped.";
}

method run-once {
    self!handle-mentions;
    $!job-queue.process-jobs(:&processer);
}

# Private helpers
method !handle-mentions {
    # For each platform that has credentials, fetch and reply
    for $!tools.available-platforms -> $platform {
        my @mentions = $!tools.get-mentions($platform);
        for @mentions -> $mention {
            my $reply = $!brain.generate-reply($mention<text>, context => { platform => $platform, user => $mention<user> });
            $!tools.reply($platform, $mention<id>, $reply);
        }
    }
}

method !schedule-daily-digest {
    start {
        loop {
            # Run at 9 AM every day – simple polling approach
            my $now = DateTime.now;
            my $target = DateTime.new(year => $now.year, month => $now.month, day => $now.day, hour => 9, minute => 0);
            if $now >= $target {
                say "Running daily digest workflow...";
                $!workflow.daily-digest;
                sleep 86400;  # sleep one day
            }
            sleep 60;
        }
    }
}

sub processer($job) {
    # Job format: { type => "post", platform => "twitter", content => "..." }
    given $job<type> {
        when "post" {
            my $tools = $*AGENT.tools;   # dynamic variable - for simplicity
            $tools.post($job<platform>, $job<content>);
        }
        # Add more job types
    }
}
use JSON::Fast;

unit class Storage::Queue;

has $.path is required;
has @!jobs;

submethod TWEAK {
    if $!path.IO.e {
        @!jobs = from-json($!path.IO.slurp);
    } else {
        @!jobs = [];
    }
}

method add(%job) {
    @!jobs.push(%job);
    self.save;
}

method process-jobs(:&processer) {
    my @remaining;
    for @!jobs -> $job {
        my $success = try { &processer($job); True }
        if $success {
            say "Processed job: $job";
        } else {
            @remaining.push($job);
        }
    }
    @!jobs = @remaining;
    self.save;
}

method save {
    $!path.IO.spurt(to-json(@!jobs));
}
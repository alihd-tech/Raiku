use Test;
use Agent::Tools;

my $tools = Agent::Tools.new(:twitter(Nil), :bluesky(Nil), :mastodon(Nil));
isa-ok $tools, Agent::Tools;

my @platforms = $tools.available-platforms;
is @platforms.elems, 0, "No platforms without credentials";

done-testing;
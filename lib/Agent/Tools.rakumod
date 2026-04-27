unit class Agent::Tools;

has $.twitter;
has $.bluesky;
has $.mastodon;
has $.brain;  # for context-aware generation

method available-platforms {
    my @p;
    @p.push("twitter") if $!twitter;
    @p.push("bluesky") if $!bluesky;
    @p.push("mastodon") if $!mastodon;
    @p;
}

method get-mentions(Str $platform) {
    given $platform {
        when "twitter"  { return $!twitter.mentions }
        when "bluesky"  { return $!bluesky.mentions }
        when "mastodon" { return $!mastodon.mentions }
        default { return [] }
    }
}

method reply(Str $platform, Str $parent-id, Str $text) {
    given $platform {
        when "twitter"  { $!twitter.reply($parent-id, $text) }
        when "bluesky"  { $!bluesky.reply($parent-id, $text) }
        when "mastodon" { $!mastodon.reply($parent-id, $text) }
    }
}

method post(Str $platform, Str $text) {
    given $platform {
        when "twitter"  { $!twitter.post($text) }
        when "bluesky"  { $!bluesky.post($text) }
        when "mastodon" { $!mastodon.post($text) }
    }
}

# These are the tool definitions that can be exposed to the LLM via llm-tool-definition
method tool-post-to-twitter(Str $text) is export(:tools) {
    $!twitter.post($text);
    return "Posted to Twitter: $text";
}

method tool-reply-to-mention(Str $tweet-id, Str $reply-text) is export(:tools) {
    $!twitter.reply($tweet-id, $reply-text);
    return "Replied to tweet $tweet-id";
}

# You can scale it your own shit baby
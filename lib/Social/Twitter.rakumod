use Cro::HTTP::Client;
use JSON::Fast;

unit class Social::Twitter;

has $.client;
has $.bearer-token;
has $.api-key;
has $.api-secret;
has $.access-token;
has $.access-secret;

submethod TWEAK {
    if $!bearer-token {
        $!client = Cro::HTTP::Client.new(:auth("Bearer $!bearer-token"));
    } else {
        # OAuth 1.0a would require more work; we simplify for demo
        die "Twitter: Only Bearer token supported in this demo";
    }
}

method post(Str $text) {
    my $body = to-json({ text => $text });
    my $response = await $!client.post('https://api.twitter.com/2/tweets', body => $body, headers => { content-type => 'application/json' });
    return $response;
}

method reply(Str $tweet-id, Str $text) {
    my $body = to-json({ text => $text, reply => { in_reply_to_tweet_id => $tweet-id } });
    my $response = await $!client.post('https://api.twitter.com/2/tweets', body => $body);
    return $response;
}

method mentions(Int :$since = 3600) {
    # Simplified: uses v2 mentions timeline endpoint
    my $url = "https://api.twitter.com/2/users/me/mentions?tweet.fields=author_id,created_at&max_results=10";
    my $response = await $!client.get($url);
    my $data = from-json($response.body);
    return $data<data>.map({ %( id => .<id>, text => .<text>, user => .<author_id> ) }).Array;
}
use Cro::HTTP::Client;
use JSON::Fast;

unit class Social::Bluesky;

has $.handle;
has $.app-password;
has $.client;
has $.session;

submethod TWEAK {
    $!client = Cro::HTTP::Client.new(:base-uri<https://bsky.social>);
    # Authenticate
    my $body = to-json({ identifier => $!handle, password => $!app-password });
    my $resp = await $!client.post('/xrpc/com.atproto.server.createSession', body => $body, headers => { content-type => 'application/json' });
    $!session = from-json($resp.body);
}

method post(Str $text) {
    my $body = to-json({
        repo => $!session<did>,
        collection => 'app.bsky.feed.post',
        record => {
            text => $text,
            createdAt => DateTime.now.utc.DateTime
        }
    });
    my $resp = await $!client.post('/xrpc/com.atproto.repo.createRecord',
        body => $body,
        headers => { Authorization => "Bearer $!session<accessJwt>", content-type => 'application/json' }
    );
    return $resp;
}

method reply(Str $parent-uri, Str $parent-cid, Str $text) {
    my $body = to-json({
        repo => $!session<did>,
        collection => 'app.bsky.feed.post',
        record => {
            text => $text,
            createdAt => DateTime.now.utc.DateTime,
            reply => { parent => { uri => $parent-uri, cid => $parent-cid }, root => { uri => $parent-uri, cid => $parent-cid } }
        }
    });
    my $resp = await $!client.post('/xrpc/com.atproto.repo.createRecord', body => $body, headers => { Authorization => "Bearer $!session<accessJwt>" });
    return $resp;
}

method mentions {
    # Bluesky doesn't have a direct mentions endpoint; you'd need to use Firehose or search.
    # Placeholder which you can think for yourself
    return [];
}
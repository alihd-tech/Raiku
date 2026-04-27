use Cro::HTTP::Client;
use JSON::Fast;

unit class Social::Mastodon;

has $.instance;
has $.access-token;
has $.client;

submethod TWEAK {
    $!client = Cro::HTTP::Client.new(:base-uri("$!instance"), headers => { Authorization => "Bearer $!access-token" });
}

method post(Str $text) {
    my $body = to-json({ status => $text });
    my $resp = await $!client.post('/api/v1/statuses', body => $body, headers => { content-type => 'application/json' });
    return $resp;
}

method reply(Str $parent-id, Str $text) {
    my $body = to-json({ status => $text, in_reply_to_id => $parent-id });
    my $resp = await $!client.post('/api/v1/statuses', body => $body);
    return $resp;
}

method mentions {
    # Get notifications that are mentions
    my $resp = await $!client.get('/api/v1/notifications?types[]=mention&limit=20');
    my $data = from-json($resp.body);
    return $data.grep(*.<type> eq 'mention').map({ %( id => .<status><id>, text => .<status><content>, user => .<status><account><acct> ) }).Array;
}
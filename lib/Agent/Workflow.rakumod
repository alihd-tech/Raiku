use LLM::Graph;

unit class Agent::Workflow;

has $.brain;
has $.tools;

method daily-digest {
    # Gather recent interactions from platforms
    my @interactions;
    for $!tools.available-platforms -> $p {
        @interactions.append($!tools.get-mentions($p));
    }
    my $text = @interactions.map(*<text>).join("\n---\n");
    my $summary = $!brain.summarize($text);
    # Optionally post the summary to a "status" account
    $!tools.post('twitter', "Daily digest: $summary") if $!tools.available-platforms.grep('twitter');
}

method chain-example {
    my %steps =
        fetch => { code => { $!tools.get-mentions('twitter') } },
        summarize => {
            llm-function => -> $mentions { $!brain.summarize($mentions.map(*<text>).join("\n")) },
            input => ['fetch']
        },
        decide => {
            llm-function => -> $summary {
                $!brain.decide-action("Summary: $summary")
            },
            input => ['summarize']
        };

    my $graph = LLM::Graph.new(%steps);
    return $graph.run;
}
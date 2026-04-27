use LLM::Functions;
use LLM::Prompts;
use JSON::Fast;

unit class Agent::Brain;

has &.llm;
has $.env;

submethod TWEAK {
    my $model   = $!env<LLM_MODEL>    // 'llama3.2:3b';
    my $host    = $!env<OLLAMA_HOST>  // 'http://localhost:11434';
    my $config = llm-configuration('Ollama', :$model, api => $host);

    &!llm = llm-function(
        llm-evaluator => $config,
        max-tokens => 150,
        temperature => 0.7
    );
}

method generate-reply(Str $context, :%context-data --> Str) {
    # Try to use LLM::Prompts template if available
    my $prompt;
    my $template-path = "resources/prompts/reply.json".IO;
    if $template-path.e {
        my $template = from-json($template-path.slurp);
        $prompt = $template<prompt>.subst('{{context}}', $context);
        $prompt .= subst('{{platform}}', %context-data<platform> // 'social media');
    } else {
        $prompt = "You are a helpful social media assistant. Reply to this @{%context-data<user>} message in a friendly, concise way: \"$context\"";
    }
    return &!llm($prompt).trim;
}

method summarize($text --> Str) {
    my $prompt = "Summarize the following text in one short paragraph:\n\n$text";
    return &!llm($prompt).trim;
}

method decide-action($observation --> Str) {
    # Use function calling eventually, but for now plain text
    my $prompt = "Based on this observation: \"$observation\", choose an action from: reply, post, ignore. Return only the action word.";
    return &!llm($prompt).trim.lc;
}
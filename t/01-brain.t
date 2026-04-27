use Test;
use Agent::Brain;
use lib 'lib';

my %env = LLM_MODEL => 'llama3.2:3b', OLLAMA_HOST => 'http://localhost:11434';
my $brain = Agent::Brain.new(:%env);

isa-ok $brain, Agent::Brain, "Brain object created";

# Skip actual LLM call if offline
if try { $brain.llm("Hello") } {
    my $reply = $brain.generate-reply("What is Raku?", context-data => { user => "testuser" });
    ok $reply.chars > 0, "Generated reply has content";
} else {
    skip "Ollama not available, skipping LLM tests", 1;
}

done-testing;
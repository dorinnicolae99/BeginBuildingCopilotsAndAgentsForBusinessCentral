namespace CustomerCreditReview;

using System.Agents;

// Defines a new agent type and specifies its implementation.
enumextension 50131 "CCRA Assistant Metadata" extends "Agent Metadata Provider"
{
    value(50131; "CCRA Assistant")
    {
        Caption = 'Customer Credit Review Assistant';

        // A single codeunit implements all three agent interfaces.
        Implementation = IAgentFactory = "CCRA Assistant",
                         IAgentMetadata = "CCRA Assistant",
                         IAgentTaskExecution = "CCRA Assistant";
    }
}
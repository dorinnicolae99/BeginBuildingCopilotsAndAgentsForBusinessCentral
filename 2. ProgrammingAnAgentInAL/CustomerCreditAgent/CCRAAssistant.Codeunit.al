namespace CustomerCreditReview;

using System.Agents;
using System.AI;
using System.Reflection;
using System.Security.AccessControl;

// Implements the agent configuration, metadata and task execution.
codeunit 50130 "CCRA Assistant" implements IAgentFactory, IAgentMetadata, IAgentTaskExecution
{
    Access = Internal;

    // IAgentFactory - Defines the default agent configuration.

    procedure GetDefaultInitials(): Text[4]
    begin
        exit('CCRA');
    end;

    // No custom setup page is required.
    procedure GetFirstTimeSetupPageId(): Integer
    begin
        exit(0);
    end;

    // Agent instances are created programmatically, not through the wizard.
    procedure ShowCanCreateAgent(): Boolean
    begin
        exit(false);
    end;

    // Associates the agent with its registered AI capability.
    procedure GetCopilotCapability(): Enum "Copilot Capability"
    begin
        exit(Enum::"Copilot Capability"::"CCRA Assistant");
    end;

    // Uses the standard Sales Order Processor profile.
    procedure GetDefaultProfile(var TempAllProfile: Record "All Profile" temporary)
    begin
        TempAllProfile."Profile ID" := 'ORDER PROCESSOR';

        // Base Application ID.
        TempAllProfile."App ID" := 'PASTE YOUR APP ID HERE';
        TempAllProfile.Insert();
    end;

    // Grants read-only permissions in the current company.
    procedure GetDefaultAccessControls(var TempAccessControlBuffer: Record "Access Control Buffer" temporary)
    begin
        TempAccessControlBuffer."Role ID" := 'D365 READ';
        TempAccessControlBuffer.Scope := TempAccessControlBuffer.Scope::System;
        TempAccessControlBuffer."App ID" := 'PASTE YOUR APP ID HERE';

        TempAccessControlBuffer."Company Name" :=
            CopyStr(CompanyName(), 1,
                MaxStrLen(TempAccessControlBuffer."Company Name"));

        TempAccessControlBuffer.Insert();
    end;

    // IAgentMetadata - Defines how the agent is presented in Business Central.

    procedure GetInitials(AgentUserId: Guid): Text[4]
    begin
        exit(GetDefaultInitials());
    end;

    // No custom configuration or summary pages are required.
    procedure GetSetupPageId(AgentUserId: Guid): Integer
    begin
        exit(0);
    end;

    procedure GetSummaryPageId(AgentUserId: Guid): Integer
    begin
        exit(0);
    end;

    // Uses the standard page for incoming and outgoing task messages.
    procedure GetAgentTaskMessagePageId(AgentUserId: Guid; MessageId: Guid): Integer
    begin
        exit(Page::"Agent Task Message Card");
    end;

    procedure GetAgentAnnotations(AgentUserId: Guid; var Annotations: Record "Agent Annotation")
    begin
    end;

    // IAgentTaskExecution - Provides hooks for additional task processing.
    // No custom processing is required for this example.

    procedure AnalyzeAgentTaskMessage(
        AgentTaskMessage: Record "Agent Task Message";
        var Annotations: Record "Agent Annotation")
    begin
    end;

    procedure GetAgentTaskUserInterventionSuggestions(
        AgentTaskUserInterventionRequestDetails: Record "Agent User Int Request Details";
        var Suggestions: Record "Agent Task User Int Suggestion")
    begin
    end;

    procedure GetAgentTaskPageContext(
        AgentTaskPageContextRequest: Record "Agent Task Page Context Req.";
        var AgentTaskPageContext: Record "Agent Task Page Context")
    begin
    end;

    // Creates the agent on first use and reuses it on subsequent calls.

    local procedure EnsureAgentExists(): Guid
    var
        TempAgentAccessControl: Record "Agent Access Control" temporary;
        TempAccessControlBuffer: Record "Access Control Buffer" temporary;
        TempAllProfile: Record "All Profile" temporary;
        Agent: Codeunit Agent;
        AgentSetup: Codeunit "Agent Setup";
        AgentUserSecurityId: Guid;
        AgentUserName: Code[50];
        Instructions: SecretText;
        AgentDisplayNameLbl: Label 'Customer Credit Review Assistant', Locked = true;
        SimilarNameErr: Label 'An agent with a similar name already exists.';
        InactiveAgentErr: Label 'The Customer Credit Review Assistant is not active.';
    begin
        // Unique internal username used to identify the agent instance.
        AgentUserName := 'CUSTOMER CREDIT REVIEW ASSISTANT';

        // Check whether the agent already exists.
        if AgentSetup.FindAgentByUserName(
            AgentUserName, AgentUserSecurityId)
        then begin
            if Agent.GetUserName(AgentUserSecurityId) <> AgentUserName then
                Error(SimilarNameErr);

            if not Agent.IsActive(AgentUserSecurityId) then
                Error(InactiveAgentErr);

            // Reuse the existing agent instead of creating another instance.
            exit(AgentUserSecurityId);
        end;

        // Allow the current user to configure and interact with the agent.
        TempAgentAccessControl."User Security ID" := UserSecurityId();

        TempAgentAccessControl."Company Name" :=
            CopyStr(CompanyName(), 1,
                MaxStrLen(TempAgentAccessControl."Company Name"));

        TempAgentAccessControl."Can Configure Agent" := true;
        TempAgentAccessControl.Insert();

        // Create a new agent instance using our metadata provider.
        AgentUserSecurityId := Agent.Create(
            Enum::"Agent Metadata Provider"::"CCRA Assistant",
            AgentUserName,
            CopyStr(AgentDisplayNameLbl, 1, 80),
            TempAgentAccessControl);

        // Assign the default profile to the agent.
        GetDefaultProfile(TempAllProfile);

        Agent.SetProfile(
            AgentUserSecurityId,
            TempAllProfile."Profile ID",
            TempAllProfile."App ID");

        // Assign the default read-only permission set.
        GetDefaultAccessControls(TempAccessControlBuffer);

        Agent.UpdateAccessControl(
            AgentUserSecurityId,
            TempAccessControlBuffer);

        // Load the agent instructions from the extension resources.
        Instructions := NavApp.GetResourceAsText('Instructions.txt');

        Agent.SetInstructions(AgentUserSecurityId, Instructions);

        // Activate the agent so it can process tasks.
        Agent.Activate(AgentUserSecurityId);

        // Persist the new agent configuration before creating its first task.
        Commit();

        exit(AgentUserSecurityId);
    end;

    // Creates a new task for the agent.

    procedure StartTask(TaskMessage: Text)
    var
        AgentTaskBuilder: Codeunit "Agent Task Builder";
        AgentUserSecurityId: Guid;
        TaskTitleLbl: Label 'Customer Credit Review';
        TaskCreatedMsg: Label 'Customer credit review task created.';
    begin
        // Create or retrieve the agent instance.
        AgentUserSecurityId := EnsureAgentExists();

        // Create an asynchronous task with the initial user message.
        AgentTaskBuilder
            .Initialize(AgentUserSecurityId, TaskTitleLbl)
            .AddTaskMessage(CopyStr(UserId(), 1, 250), TaskMessage)
            .Create();

        Message(TaskCreatedMsg);
    end;
}
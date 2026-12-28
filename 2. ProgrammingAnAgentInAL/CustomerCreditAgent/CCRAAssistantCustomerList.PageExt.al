namespace CustomerCreditReview;

using Microsoft.Sales.Customer;

// Adds an action to review the credit status of selected customers.
pageextension 50134 "CCRA Assistant Customer List" extends "Customer List"
{
    actions
    {
        addlast(Processing)
        {
            action(ReviewCustomerCreditAssistant)
            {
                ApplicationArea = All;
                Caption = 'Review Customer Credit with AI';
                Image = Task;
                ToolTip = 'Review the credit status of the selected customers using an AI agent.';

                trigger OnAction()
                var
                    Customer: Record Customer;
                    CCRAAgent: Codeunit "CCRA Assistant";
                    CustomerNos: Text;
                    NoCustomerErr: Label 'Select at least one customer.';
                    TooManyCustomersErr: Label 'Select a maximum of 10 customers.';
                    ReviewRequestLbl: Label 'Review the credit status of customers with numbers: %1.', Comment = '%1 = Customer numbers', Locked = true;
                begin
                    // Retrieve the customers selected by the user.
                    CurrPage.SetSelectionFilter(Customer);

                    // Validate the selection.
                    if Customer.IsEmpty() then
                        Error(NoCustomerErr);

                    if Customer.Count() > 10 then
                        Error(TooManyCustomersErr);

                    // Build a comma-separated list of customer numbers.
                    if Customer.FindSet() then
                        repeat
                            if CustomerNos <> '' then
                                CustomerNos += ', ';

                            CustomerNos += Customer."No.";
                        until Customer.Next() = 0;

                    // Send the review request to the agent.
                    CCRAAgent.StartTask(
                        StrSubstNo(ReviewRequestLbl, CustomerNos));
                end;
            }
        }

        // Promote the action to the main action bar.
        addlast(Category_Process)
        {
            actionref(ReviewCustomerCreditAssistant_Promoted; ReviewCustomerCreditAssistant)
            {
            }
        }
    }
}
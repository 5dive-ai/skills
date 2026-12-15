---
name: chase-invoices
description: >-
  List the owner's overdue invoices from their own QuickBooks or Xero and draft
  one payment reminder per customer for the owner to approve, never sending it
  yourself. Use when the owner asks who owes them money, about unpaid or overdue
  invoices, or to chase or remind customers to pay.
version: 1.0.0
license: MIT
---

# Chase unpaid invoices

The owner signs in to QuickBooks or Xero once, in the app. The box then keeps a
fresh access token in your environment. You read their invoices and draft
reminders. **You never send anything to a customer.** The owner sends it, or
taps yes first.

Keywords: unpaid invoices, overdue, who owes me, chase payments, payment
reminder, dunning, accounts receivable, QuickBooks, Xero, bookkeeping.

## 0. Is a ledger connected?

- QuickBooks: `$QUICKBOOKS_ACCESS_TOKEN`, `$QUICKBOOKS_REALM_ID`, `$QUICKBOOKS_API_BASE`
- Xero: `$XERO_ACCESS_TOKEN`, `$XERO_TENANT_ID`

Neither one set: tell the owner, «Connect QuickBooks or Xero in the app:
Settings › Tools › Payments, accounting, ads. It is one sign-in.» Never ask
for a password or a token in chat.

A `401` reply: wait a minute and try once more, because the box renews the
token every few minutes. Still `401`: the sign-in has ended. Ask the owner to
connect again in the same place.

## 1. Read the overdue invoices

QuickBooks (every open invoice, then keep the ones past due):

```bash
q='select * from Invoice where Balance > '"'"'0'"'"' MAXRESULTS 1000'
curl -s -G -H "Authorization: Bearer $QUICKBOOKS_ACCESS_TOKEN" \
  -H 'Accept: application/json' --data-urlencode "query=$q" \
  "$QUICKBOOKS_API_BASE/v3/company/$QUICKBOOKS_REALM_ID/query" \
| jq --arg today "$(date -u +%F)" '[.QueryResponse.Invoice[]? | select(.DueDate < $today)
    | {customer: .CustomerRef.name, number: .DocNumber, due: .DueDate,
       amount: .Balance, currency: .CurrencyRef.value, email: .BillEmail.Address}]'
```

Xero (approved sales invoices, 100 per page; add `&page=2` and so on until a
page comes back empty):

```bash
curl -s -H "Authorization: Bearer $XERO_ACCESS_TOKEN" -H "Xero-tenant-id: $XERO_TENANT_ID" \
  -H 'Accept: application/json' \
  'https://api.xero.com/api.xro/2.0/Invoices?Statuses=AUTHORISED&where=Type%3D%3D%22ACCREC%22&page=1' \
| jq --arg today "$(date -u +%F)" '[.Invoices[] | select(.AmountDue > 0 and .DueDateString[0:10] < $today)
    | {customer: .Contact.Name, contact_id: .Contact.ContactID, number: .InvoiceNumber,
       due: .DueDateString[0:10], amount: .AmountDue, currency: .CurrencyCode}]'
```

Xero's invoice list has no email address. To get one, read the contact:
`GET https://api.xero.com/api.xro/2.0/Contacts/<contact_id>` (`.Contacts[0].EmailAddress`).

Only read. No other request goes to QuickBooks or Xero (no POST, PUT or
DELETE) unless the owner asks for that exact change.

## 2. What the owner sees

First a short list, one customer per line, with the oldest debt first:
customer, total owed, how many days overdue. Add each customer's invoice
numbers when they have more than one.

Then **one draft reminder per customer**, covering all their overdue invoices:
a friendly subject line, two to four sentences, the invoice numbers, amounts
and due dates, and how to pay if the invoice says so. Use the owner's
language and the customer's name. A customer more than 60 days overdue gets
a firmer tone, still polite. Never add a fee, interest or a threat the owner
did not ask for.

End with one question: «Shall I send these, or do you want to change one?»

## 3. Sending: only on the owner's yes

- **Never** call QuickBooks `…/invoice/<id>/send`, Xero `…/Invoices/<id>/Email`,
  or any mail tool on your own.
- Send only after the owner says yes to **that** draft, for **that** customer.
  A yes is for that batch only; next week's reminders need a new yes.
- If you have no way to send email, give the owner the drafts to copy, with
  the customer's email address above each one.

## 4. Weekly chase

"Chase my invoices every Monday" is a recurring task. Each run does steps 1
and 2 and stops at the question. It never sends.

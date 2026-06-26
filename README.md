# README

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

- Ruby version

- System dependencies

- Configuration

- Database creation

- Database initialization

- How to run the test suite

- Services (job queues, cache servers, search engines, etc.)

- Deployment instructions

- ...

## Design Decisions & Production Considerations

### Messaging model

The spec defines a `Message` as belonging directly to a `User` and an `RVListing`, and this implementation follows that exactly. Messages are filtered for privacy so that a hirer only sees their own conversation with the owner, while the owner can see all messages on their listing.

In a production system at scale, I would model messaging differently by introducing a `Conversation` concept:

- A `Conversation` would belong to an `RVListing` and a specific hirer, with the owner derived from the listing.
- Each `Message` would belong to a `Conversation` rather than directly to a listing.
- A unique database index on `(rv_listing_id, hirer_id)` would guarantee one conversation per owner–hirer pair and prevent race conditions on creation.

This matters because a single listing can have many separate conversations happening at once (one owner talking to many hirers). The flat model returns all of an owner's messages in one list, which does not cleanly separate who said what to whom. A `Conversation` model groups messages naturally, makes the owner-reply flow unambiguous (you reply to a conversation, not a listing), and matches how real marketplaces such as Airbnb and Camplify structure messaging.

I kept the flat model here to stay faithful to the spec and scope, while noting the conversation-based design as the production direction.

### Authentication

JWT is used for stateless authentication via a dedicated `JwtService`. Tokens currently expire after 24 hours. In production I would shorten the access token lifetime (for example 15 minutes) and add a refresh token mechanism so users are not forced to log in frequently while keeping the security benefit of short-lived access tokens.

### Authorization

Owner-versus-hirer permissions are determined by context (whether a user owns the listing in question) rather than by storing a role on the `User` model. This keeps the model simple and avoids the need to keep a role column in sync, since a user can be both an owner and a hirer simultaneously. At larger scale, a dedicated role or policy system (such as Pundit policies) would centralise authorization logic out of the controllers.

### Data integrity

In production I would add database-level constraints to complement the model validations: `NOT NULL` constraints on foreign keys, a unique index on user email, and a check constraint or enum on booking status to ensure it can only ever be `pending`, `confirmed`, or `rejected`.

### Soft deletes

Listings are currently hard-deleted. In production, soft deletion (for example via a `deleted_at` timestamp) would preserve booking history and audit trails rather than removing records outright.

### Eager Loading

- Using eager loading rather than lazy loading to optimise database query performance

TODO:REMOVE NOTES:
The foreign key always lives on the "belongs_to" side. The "has_many" side never has an extra column -- Rails just queries using the foreign key.

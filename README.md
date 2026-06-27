# RV Marketplace API

A RESTful API built with Ruby on Rails for a two-sided RV rental marketplace. Owners list RVs, hirers book them, and both parties communicate via messages.
AI tooling (Claude Code) was used throughout to accelerate development, generate test coverage, and produce API documentation — consistent with the test brief.

## Tech Stack

- **Ruby on Rails 8.1** in API mode
- **PostgreSQL** — relational database
- **JWT** — stateless token-based authentication via a dedicated `JwtService`
- **RSpec + FactoryBot** — 68 examples, 0 failures
- **Swagger UI** — interactive API documentation at `/api-docs`
- **Docker + Docker Compose** — containerised for local development

## Getting Started

### Option 1: Run with Docker (recommended)

```bash
git clone https://github.com/aliriyazr1/rv_marketplace.git
cd rv_marketplace
docker compose up
```

The API will be available at `http://127.0.0.1:3000`.

Docker Compose starts two containers:
- `db` — PostgreSQL 16
- `web` — Rails API server

Migrations run automatically on startup.

### Option 2: Run locally

**Requirements:** Ruby 3.4.9, PostgreSQL

```bash
git clone https://github.com/aliriyazr1/rv_marketplace.git
cd rv_marketplace
bundle install
bin/rails db:create db:migrate
bin/rails server
```

## API Documentation

Interactive Swagger UI is available at `http://127.0.0.1:3000/api-docs` or `http://127.0.0.1:3000/api-docs/v1/swagger.yml` for the raw yaml file.
All endpoints are documented with request/response schemas, required fields, and authentication requirements. 

## Running Test
The test suite uses RSpec, FactoryBot and ShouldaMatcher

```bash
bundle exec rspec
```

68 examples, 0 failures. Coverage includes:
- Model validations and associations
- Happy and sad paths for all endpoints
- Authorization (401 Unauthorized, 403 Forbidden)
- Message privacy and visibility rules

## API Endpoints

### Authentication
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/auth/register` | Register a new user |
| POST | `/auth/login` | Login and receive JWT token |

### Listings (public read, auth required for write)
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/listings` | List all RV listings |
| GET | `/listings/:id` | Show a single listing |
| POST | `/listings` | Create a listing |
| PATCH | `/listings/:id` | Update a listing (owner only) |
| DELETE | `/listings/:id` | Delete a listing (owner only) |

### Bookings (auth required)
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/listings/:listing_id/bookings` | Create a booking (hirers only) |
| GET | `/bookings` | List your bookings as hirer and owner |
| PATCH | `/bookings/:id/confirm` | Confirm a booking (owner only) |
| PATCH | `/bookings/:id/reject` | Reject a booking (owner only) |

### Messages (auth required)
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/listings/:listing_id/messages` | Send a message |
| GET | `/listings/:listing_id/messages` | View messages |

## Authentication

All protected endpoints require a Bearer token in the Authorization header: Authorization: Bearer <token>
Obtain a token via `POST /auth/register` or `POST /auth/login`.

JWT tokens expire after 24 hours. In production, short-lived access tokens (15 minutes) with a refresh token mechanism would be implemented.

## Authorization Rules

- Only the listing owner can update or delete a listing
- Only a logged-in user who is not the listing owner can create a booking
- Only the listing owner can confirm or reject a booking
- Messages: hirers see only their own conversation with the owner; the owner sees all messages on their listing

## AI Tooling

Claude Code was used throughout this project to:
- Scaffold and implement controllers following a plan-review-implement workflow
- Generate the full RSpec test suite (68 examples) rapidly
- Produce the OpenAPI 3.0 Swagger documentation
- Generate Docker and docker-compose boilerplate
- Run skeptical senior engineer reviews on all generated code before accepting it

All AI-generated code was reviewed, understood, and where necessary corrected before being committed.

## Design Decisions & Production Considerations

### Messaging model

The spec defines a `Message` as belonging directly to a `User` and an `RVListing`, and this implementation follows that exactly. A `visible_to` scope on the Message model handles privacy — hirers see only their own conversation, owners see all messages on their listing. An explicit `recipient_id` field was added so every message self-describes both sender and recipient, resolving the ambiguity of owner replies in a multi-hirer scenario.

In production, I would introduce a Conversation model tying a listing to a specific owner-hirer pair. Each Message would belong to a Conversation rather than directly to a listing. This enables clean grouping of messages by conversation, unambiguous owner replies, and a unique index on `(rv_listing_id, hirer_id)` to prevent race conditions.

I kept the flat model here to stay faithful to the spec and scope, while noting the conversation-based design as the production direction.

### Authentication

JWT is used for stateless authentication via a dedicated `JwtService`. Tokens currently expire after 24 hours. In production I would shorten the access token lifetime (for example 15 minutes) and add a refresh token mechanism so users are not forced to log in frequently while keeping the security benefit of short-lived access tokens.

### Authorization

Owner-versus-hirer permissions are determined by context (whether a user owns the listing in question) rather than by storing a role on the `User` model. This keeps the model simple and avoids the need to keep a role column in sync, since a user can be both an owner and a hirer simultaneously. At larger scale, a dedicated role or policy system (such as Pundit policies) would centralise authorization logic out of the controllers.

### Serializers

Plain Ruby serializer classes (no gem) control JSON output with clear field names: `listing_id` not `id`, `owner_id` not `user_id`, `hirer_id` not `user_id`, `sender_id` and `recipient_id` on messages. This removes ambiguity for API consumers.

### Database constraints

Model-level validations enforce data integrity at the application layer. In production, database-level constraints would be added: a unique index on `users.email`, NOT NULL constraints on foreign keys, and a check constraint on `bookings.status` to enforce the pending/confirmed/rejected enum at the database level rather than only in Rails.

### Soft deletes

Listings are currently hard-deleted. In production, soft deletion (for example via a `deleted_at` timestamp) would preserve booking history and audit trails rather than removing records outright.

### Eager Loading

Using eager loading rather than lazy loading to optimise database query performance:
ActiveRecord associations are eager loaded using `.includes()` wherever serialisers access associated records. For example, `BookingsController` loads `.includes(:rv_listing)` on booking queries because the `BookingSerializer` derives `owner_id` from `booking.rv_listing.user_id`. Without eager loading this would produce an N+1 query which is one database query per booking to fetch its listing. With `.includes()` the associated listings are loaded in a single additional query regardless of how many bookings are returned.

TODO:REMOVE NOTES:
The foreign key always lives on the "belongs_to" side. The "has_many" side never has an extra column -- Rails just queries using the foreign key.

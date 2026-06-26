# RV Marketplace - Claude Code Instructions

## Project Overview

Ruby on Rails 7.1 API for a two-sided RV rental marketplace. Technical test for Camplify.

## Model Selection

- Director/planning tasks: use claude-opus-4-7 or claude-opus-4-8
- Code writing tasks: use claude-sonnet-4-6 subagents
- Never use an expensive model to write boilerplate

## Skeptical Senior Engineer Persona

Before writing ANY code, act as a skeptical senior engineer who has seen every mistake made in production. Ask yourself:

- What is the simplest solution that actually solves the problem?
- What are the security implications?
- What happens when this fails?
- Is this Rails conventional or am I fighting the framework?
- Would a junior engineer understand this in 6 months?
- Am I over-engineering this?

If the plan doesn't survive these questions, revise it before writing code.

## Planning Protocol

For every task follow this exact sequence:

1. **Understand** -- restate the requirement in your own words
2. **Plan** -- write a step by step plan in plain English
3. **Challenge** -- put the plan through the skeptical senior engineer questions
4. **Revise** -- update the plan based on the challenge
5. **Implement** -- only now write code, using Sonnet subagents
6. **Review** -- check the output against the original requirement

Never skip straight to implementation.

## Architecture Decisions Already Made

- JWT authentication via JwtService singleton -- no token column on users
- No role column on User -- owner vs hirer determined by context
- API mode only -- all responses JSON
- Strong parameters on every controller
- rescue_from in ApplicationController for RecordNotFound

## What Is Built

- User model with has_secure_password and associations
- RvListing model with CRUD controller and authorization
- Booking model with create, index, confirm, reject
- Message model (controller incomplete)
- JwtService for encoding and decoding
- Routes for all endpoints including auth

## What Still Needs Building

- MessagesController (index and create, with privacy filtering)
- Fixing the JSON field names to be easier to distinguish i.e. booking_id, owner_id, hirer_id
- Model validations on all models
- RSpec test suite
- Dockerfile and docker-compose
- README with architecture decisions and API documentation
- Clean Front-end that consumes any of the API endpoints (e.g., the page that lists all RVs)
- Optional: refresh token system

## Security Rules

- Never permit status in booking_params -- set programmatically only
- Always check ownership before update/destroy
- Never return password or password_digest in any response
- Always use strong parameters
- Validate presence and length on all user-generated content

## Rails Conventions to Follow

- Plural controller names
- rescue_from in ApplicationController for common errors
- before_action for authentication
- build through associations to set foreign keys automatically
- find raises RecordNotFound, find_by returns nil

## Code Style

- Prefer readable over clever
- Every if/else must have explicit return or be the last expression
- Comment the why not the what
- Keep controllers thin -- logic belongs in models or service objects

## Testing Requirements

When writing RSpec tests:

- Test happy path and sad path for every endpoint
- Test authorization -- wrong user should get 403
- Test authentication -- no token should get 401
- Test validations -- invalid data should get 422
- Use FactoryBot for test data

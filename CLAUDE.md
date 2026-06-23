# RV Marketplace - Claude Code Instructions

## Project Overview

Ruby on Rails 7 API for a two-sided RV rental marketplace. Built as a technical test for Camplify.

## My Learning Goals

When making ANY change, please:

- Explain what you are doing and why before writing any code
- Describe what the code does line by line if it is non-obvious
- Always present at least two alternatives when there is a meaningful choice to make
- Clearly flag which option is more production-standard and why
- Flag anything that is a shortcut or simplified version of what production code would look like
- If there is a Rails convention being followed, name it explicitly

## Tech Stack

- Ruby on Rails 7.1 in API mode
- PostgreSQL
- JWT for authentication (gem: jwt)
- RSpec for testing (not yet installed)

## Architecture Decisions Made So Far

- JWT over simple token auth: chosen because it is stateless and industry standard. No token column on users table.
- No role column on User: owner vs hirer is determined by context (whether the user owns the specific listing in question) rather than stored role
- API mode only: no views, all responses are JSON

## What We Have Built

- User model with has_many associations to rv_listings, bookings, messages
- RvListing model belonging to user, has_many bookings and messages
- Booking model belonging to user and rv_listing, with status field
- Message model belonging to user and rv_listing

## What Still Needs Building

- Authentication controller (register, login) using JWT
- ApplicationController with JWT decode and current_user helper
- ListingsController with full CRUD and authorization
- BookingsController with create, confirm, reject endpoints
- MessagesController
- Routes
- Validations on all models
- RSpec test suite
- Dockerfile and docker-compose
- API documentation

## Authorization Rules

- Only authenticated users can create listings
- Only the listing owner can update or delete a listing
- Only a logged-in non-owner can create a booking
- Only the listing owner can confirm or reject a booking

## Code Style Preferences

- Prefer explicit and readable code over clever one-liners
- Always use strong parameters in controllers
- Always check authorization explicitly rather than relying on implicit behaviour

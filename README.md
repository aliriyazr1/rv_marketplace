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

# Design Decisions/Choices:
- Chose to keep the tokens valid for 24 hours. In actuality, they would be kept for around 15-30 minutes with a refresh token functionality but this is a "nice to "have not a "must have" for this test




TODO:REMOVE NOTES:
The foreign key always lives on the "belongs_to" side. The "has_many" side never has an extra column -- Rails just queries using the foreign key.
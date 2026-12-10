---
title: Pipelines [UNRELEASED]
published: true
menu: Pipelines
---

<{ :toc }>

A pipeline is work that runs later, like sending emails or processing data. Each one is queued in your database first, so it isn't lost when your app restarts. It runs once, even when you run many copies of your app. If it fails it runs again later.

> [!note]
> Pipelines are also known as jobs, workers, tasks, cron jobs and queues.

Work that should happen right now doesn't need a pipeline. Use [events](/docs/events) and [observers](/docs/observers) for that.

## Setup

Pipelines wait in a `queue` table in your database. Make it in a migration:

```ruby
Sequel.migration do
  up { Rain::Pipelines.create_table(self) }
  down { drop_table(:queue) }
end
```

If your app already has a `queue` table, give pipelines another name. Set it before your migration runs and when your app boots:

```ruby
Rain::Pipelines.table = :pipeline_queue
```

Pipelines use the database you give [LowData](/docs/data).

## Defining pipelines

A pipeline is a class with a method for each step:

```ruby
class OrderPipeline < Pipeline
  def check_stock
    # The first step can return a value.
  end

  def remit(event: PipelineEvent)
    # Each step after that gets what the step before it returned.
    event.value
  end

  def confirm(event: PipelineEvent)
    # event.data is the data the pipeline was given.
    event.data[:order_id]
  end
end
```

A step gets a `PipelineEvent` with:
- `value` what the step before it returned
- `data` the data the pipeline was given
- `attempt` which try this is, starting at 1

## Running pipelines

### From anywhere

List the steps in the order they run, then any data:

```ruby
OrderPipeline[:check_stock, :remit, :confirm, order_id: 7]
```

This queues the pipeline and returns straight away. The steps run soon after in one of your app's processes.

The data is saved as JSON. Give it numbers and strings and lists and hashes, not Ruby objects. Keys come back as symbols.

### On a schedule

A pipeline can observe time itself:

```ruby
class ReportPipeline < Pipeline
  observe Interval[every_minute: 3, at_hour: 2]

  def self.tick = self[:gather, :send_report]
end
```

Every copy of your app ticks, but each tick queues the pipeline once. So it runs once however many copies you run.

## When a step fails

If a step raises an error, the pipeline runs again later from its first step. It waits 15 seconds, then twice as long each time, up to an hour. After 10 tries it stops and keeps its error in the queue.

Because a pipeline can run again, write steps that are safe to run twice. For example, check an email wasn't sent already before sending it.

If a process stops in the middle of a pipeline, another process runs it again after 10 minutes.

## How it runs

Each process checks the queue every second and runs pipelines one at a time. Finished ones are kept for a day and then deleted.

Pipelines run on the same thread as your app's other intervals, so a long one holds them up until it finishes.

## Integrations

Job frameworks like Sidekiq have their place and Raindeer is completely open to integrating with these libraries.

Please consider contributing an integration to Raindeer.

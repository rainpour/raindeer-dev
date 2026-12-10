---
title: Services
published: true
---

<{ :toc }>

A service is a part of your app that another Raindeer app can run. One app sends an event and another app answers it. The [Ecosystem](https://github.com/raindeer-rb/ecosystem) gem connects them.

Your code sends the event the same way wherever the answer comes from. So you can start with everything in one app and move a service to its own app later without changing the code that uses it.

## Installing

Gemfile:
```ruby
gem 'ecosystem'
```

## Service events

A service event says what happened. Make one by naming a class after it:

```ruby
class RemitEvent < Ecosystem::ServiceEvent; end
```

Give it the data the other side needs:

```ruby
RemitEvent.new(data: { order_id: 7 })
```

The data travels as JSON. Send numbers and strings and lists and hashes, not Ruby objects.

## Sending

Send the event through a [provider](/docs/dependencies):

```ruby
Providers['service.remittance'].trigger(event: RemitEvent.new(data: { order_id: 7 }))
```

`trigger` gives back the answer.

## Answering

The app that answers observes the event like any other:

```ruby
class Remittance < LowNode
  observe RemitEvent

  def receive(event:)
    { remitted: event.data[:order_id] }
  end
end
```

The first answer that isn't `nil` goes back to the sender.

## In one app

While the service lives in the same app, use a local service:

```ruby
Providers.define('service.remittance') do
  Ecosystem::LocalService.new
end
```

## In another app

When the service moves to its own app, change only the provider:

```ruby
Providers.define('service.remittance') do
  Ecosystem::RemoteService.new(url: 'https://remittance.internal/ecosystem/events', secret: ENV.fetch('ECOSYSTEM_SECRET'))
end
```

The other app needs a node that takes the events in:

```ruby
class EcosystemNode < LowNode
  observe '/ecosystem/events'

  RECEIVER = Ecosystem::Receiver.new(secret: ENV.fetch('ECOSYSTEM_SECRET'))

  def receive(event:)
    RECEIVER.respond(raw_body: event.raw_body, signature: Array(event.request.headers['x-ecosystem-signature']).first)
  end
end
```

Both apps use the same secret. Each event is signed with it, and an event that isn't signed or is more than 5 minutes old is turned away.

## When things go wrong

A call to another app can fail in ways a call in the same app can't. The app may be down or slow, or its code may raise an error. All of these raise `Ecosystem::ServiceError` in the sender:

```ruby
begin
  Providers['service.remittance'].trigger(event: RemitEvent.new(data: { order_id: 7 }))
rescue Ecosystem::ServiceError => e
  # Try again later or tell the customer.
end
```

An event can arrive twice, like when a sender tries again after a timeout. Write answers that are safe to run twice.

## Traces

Every service event that one request causes shares a trace. The app that answers starts its own [event tree](/docs/events) with the same trace. So you can follow one request across all your apps.

> [!note]
> Only subclasses of `Ecosystem::ServiceEvent` can be sent. An app that takes events in never makes any other class from what it's sent.

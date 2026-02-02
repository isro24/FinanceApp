abstract class DomainEvent {
  final DateTime timestamp;
  DomainEvent() : timestamp = DateTime.timestamp();
}

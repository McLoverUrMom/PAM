import 'package:eventhub/data/auth_api.dart';
import 'package:eventhub/data/mock_event_repository.dart';
import 'package:eventhub/data/mock_ticket_repository.dart';
import 'package:eventhub/main.dart';

EventHubApp mockApp({AuthApi? authApi}) => EventHubApp(
  authApi: authApi,
  eventRepository: MockEventRepository(),
  ticketRepository: MockTicketRepository(),
);

import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:twilio_flutter/src/account/repositories/twilio_account_repository.dart';
import 'package:twilio_flutter/src/account/repositories/twilio_account_repository_impl.dart';
import 'package:twilio_flutter/src/content/repositories/twilio_content_repository.dart';
import 'package:twilio_flutter/src/content/repositories/twilio_content_repository_impl.dart';
import 'package:twilio_flutter/src/conversations/repositories/twilio_conversations_repository.dart';
import 'package:twilio_flutter/src/conversations/repositories/twilio_conversations_repository_impl.dart';
import 'package:twilio_flutter/src/email/repositories/twilio_email_repository.dart';
import 'package:twilio_flutter/src/email/repositories/twilio_email_repository_impl.dart';
import 'package:twilio_flutter/src/email/services/twilio_email_service.dart';
import 'package:twilio_flutter/src/email/services/twilio_email_service_impl.dart';
import 'package:twilio_flutter/src/lookup/repositories/twilio_lookup_repository.dart';
import 'package:twilio_flutter/src/lookup/repositories/twilio_lookup_repository_impl.dart';
import 'package:twilio_flutter/src/messaging_service/repositories/twilio_messaging_service_repository.dart';
import 'package:twilio_flutter/src/messaging_service/repositories/twilio_messaging_service_repository_impl.dart';
import 'package:twilio_flutter/src/messenger/repository/twilio_messenger_repository.dart';
import 'package:twilio_flutter/src/messenger/repository/twilio_messenger_repository_impl.dart';
import 'package:twilio_flutter/src/messenger/services/twilio_messenger_service.dart';
import 'package:twilio_flutter/src/messenger/services/twilio_messenger_service_impl.dart';
import 'package:twilio_flutter/src/monitor/repositories/twilio_monitor_repository.dart';
import 'package:twilio_flutter/src/monitor/repositories/twilio_monitor_repository_impl.dart';
import 'package:twilio_flutter/src/segment/repositories/twilio_segment_repository.dart';
import 'package:twilio_flutter/src/segment/repositories/twilio_segment_repository_impl.dart';
import 'package:twilio_flutter/src/serverless/repositories/twilio_serverless_repository.dart';
import 'package:twilio_flutter/src/serverless/repositories/twilio_serverless_repository_impl.dart';
import 'package:twilio_flutter/src/sms/repository/twilio_sms_repository_impl.dart';
import 'package:twilio_flutter/src/sms/services/twilio_sms_service.dart';
import 'package:twilio_flutter/src/sms/services/twilio_sms_service_impl.dart';
import 'package:twilio_flutter/src/studio/repositories/twilio_studio_repository.dart';
import 'package:twilio_flutter/src/studio/repositories/twilio_studio_repository_impl.dart';
import 'package:twilio_flutter/src/sync/repositories/twilio_sync_repository.dart';
import 'package:twilio_flutter/src/sync/repositories/twilio_sync_repository_impl.dart';
import 'package:twilio_flutter/src/taskrouter/repositories/twilio_taskrouter_repository.dart';
import 'package:twilio_flutter/src/taskrouter/repositories/twilio_taskrouter_repository_impl.dart';
import 'package:twilio_flutter/src/verify/repository/twilio_verify_repository.dart';
import 'package:twilio_flutter/src/verify/repository/twilio_verify_repository_impl.dart';
import 'package:twilio_flutter/src/verify/services/twilio_verify_service.dart';
import 'package:twilio_flutter/src/verify/services/twilio_verify_service_impl.dart';
import 'package:twilio_flutter/src/video/repositories/twilio_video_repository.dart';
import 'package:twilio_flutter/src/video/repositories/twilio_video_repository_impl.dart';
import 'package:twilio_flutter/src/voice/repositories/twilio_voice_repository.dart';
import 'package:twilio_flutter/src/voice/repositories/twilio_voice_repository_impl.dart';
import 'package:twilio_flutter/src/whatsapp/services/twilio_whatsapp_service.dart';

import '../../sms/repository/twilio_sms_repository.dart';
import '../../whatsapp/repositories/twilio_whatsapp_repository.dart';
import '../../whatsapp/repositories/twilio_whatsapp_repository_impl.dart';
import '../../whatsapp/services/twilio_whatsapp_service_impl.dart';

final GetIt locator = GetIt.instance;

void registerServices() {
  // HTTP client
  if (!locator.isRegistered<http.Client>(instanceName: "http.client")) {
    locator.registerSingleton<http.Client>(http.Client(),
        instanceName: "http.client");
  }
  // Twilio SMS
  if (!locator.isRegistered<TwilioSmsRepository>(
      instanceName: "TwilioSMSRepositoryImpl")) {
    locator.registerSingleton<TwilioSmsRepository>(TwilioSMSRepositoryImpl(),
        instanceName: "TwilioSMSRepositoryImpl");
  }
  if (!locator.isRegistered<TwilioSMSService>(
      instanceName: "TwilioSMSServiceImpl")) {
    locator.registerSingleton<TwilioSMSService>(TwilioSMSServiceImpl(),
        instanceName: "TwilioSMSServiceImpl");
  }
  // Twilio WhatsApp
  if (!locator.isRegistered<TwilioWhatsAppRepository>(
      instanceName: "TwilioWhatsAppRepositoryImpl")) {
    locator.registerSingleton<TwilioWhatsAppRepository>(
        TwilioWhatsAppRepositoryImpl(),
        instanceName: "TwilioWhatsAppRepositoryImpl");
  }
  if (!locator.isRegistered<TwilioWhatsAppService>(
      instanceName: "TwilioWhatsAppServiceImpl")) {
    locator.registerSingleton<TwilioWhatsAppService>(
        TwilioWhatsAppServiceImpl(),
        instanceName: "TwilioWhatsAppServiceImpl");
  }
  // Twilio Email (SendGrid)
  if (!locator.isRegistered<TwilioEmailRepository>(
      instanceName: "TwilioEmailRepositoryImpl")) {
    locator.registerSingleton<TwilioEmailRepository>(
        TwilioEmailRepositoryImpl(),
        instanceName: "TwilioEmailRepositoryImpl");
  }
  if (!locator.isRegistered<TwilioEmailService>(
      instanceName: "TwilioEmailServiceImpl")) {
    locator.registerSingleton<TwilioEmailService>(TwilioEmailServiceImpl(),
        instanceName: "TwilioEmailServiceImpl");
  }
  // Twilio Messenger
  if (!locator.isRegistered<TwilioMessengerRepository>(
      instanceName: "TwilioMessengerRepositoryImpl")) {
    locator.registerSingleton<TwilioMessengerRepository>(
        TwilioMessengerRepositoryImpl(),
        instanceName: "TwilioMessengerRepositoryImpl");
  }
  if (!locator.isRegistered<TwilioMessengerService>(
      instanceName: "TwilioMessengerServiceImpl")) {
    locator.registerSingleton<TwilioMessengerService>(
        TwilioMessengerServiceImpl(),
        instanceName: "TwilioMessengerServiceImpl");
  }
  // Twilio verify
  if (!locator.isRegistered<TwilioVerifyRepository>(
      instanceName: "TwilioVerifyRepositoryImpl")) {
    locator.registerSingleton<TwilioVerifyRepository>(
        TwilioVerifyRepositoryImpl(),
        instanceName: "TwilioVerifyRepositoryImpl");
  }
  if (!locator.isRegistered<TwilioVerifyService>(
      instanceName: "TwilioVerifyServiceImpl")) {
    locator.registerSingleton<TwilioVerifyService>(TwilioVerifyServiceImpl(),
        instanceName: "TwilioVerifyServiceImpl");
  }
  // Twilio Lookup
  if (!locator.isRegistered<TwilioLookupRepository>(
      instanceName: "TwilioLookupRepositoryImpl")) {
    locator.registerSingleton<TwilioLookupRepository>(
        TwilioLookupRepositoryImpl(),
        instanceName: "TwilioLookupRepositoryImpl");
  }
  // Twilio Messaging Services Admin
  if (!locator.isRegistered<TwilioMessagingServiceRepository>(
      instanceName: "TwilioMessagingServiceRepositoryImpl")) {
    locator.registerSingleton<TwilioMessagingServiceRepository>(
        TwilioMessagingServiceRepositoryImpl(),
        instanceName: "TwilioMessagingServiceRepositoryImpl");
  }
  // Twilio Voice
  if (!locator.isRegistered<TwilioVoiceRepository>(
      instanceName: "TwilioVoiceRepositoryImpl")) {
    locator.registerSingleton<TwilioVoiceRepository>(
        TwilioVoiceRepositoryImpl(),
        instanceName: "TwilioVoiceRepositoryImpl");
  }
  // Twilio Content
  if (!locator.isRegistered<TwilioContentRepository>(
      instanceName: "TwilioContentRepositoryImpl")) {
    locator.registerSingleton<TwilioContentRepository>(
        TwilioContentRepositoryImpl(),
        instanceName: "TwilioContentRepositoryImpl");
  }
  // Twilio Conversations
  if (!locator.isRegistered<TwilioConversationsRepository>(
      instanceName: "TwilioConversationsRepositoryImpl")) {
    locator.registerSingleton<TwilioConversationsRepository>(
        TwilioConversationsRepositoryImpl(),
        instanceName: "TwilioConversationsRepositoryImpl");
  }
  // Twilio Account (Subaccounts, Phone Numbers, Usage)
  if (!locator.isRegistered<TwilioAccountRepository>(
      instanceName: "TwilioAccountRepositoryImpl")) {
    locator.registerSingleton<TwilioAccountRepository>(
        TwilioAccountRepositoryImpl(),
        instanceName: "TwilioAccountRepositoryImpl");
  }
  // Twilio Studio
  if (!locator.isRegistered<TwilioStudioRepository>(
      instanceName: "TwilioStudioRepositoryImpl")) {
    locator.registerSingleton<TwilioStudioRepository>(
        TwilioStudioRepositoryImpl(),
        instanceName: "TwilioStudioRepositoryImpl");
  }
  // Twilio Sync
  if (!locator.isRegistered<TwilioSyncRepository>(
      instanceName: "TwilioSyncRepositoryImpl")) {
    locator.registerSingleton<TwilioSyncRepository>(TwilioSyncRepositoryImpl(),
        instanceName: "TwilioSyncRepositoryImpl");
  }
  // Twilio Video
  if (!locator.isRegistered<TwilioVideoRepository>(
      instanceName: "TwilioVideoRepositoryImpl")) {
    locator.registerSingleton<TwilioVideoRepository>(
        TwilioVideoRepositoryImpl(),
        instanceName: "TwilioVideoRepositoryImpl");
  }
  // Twilio TaskRouter
  if (!locator.isRegistered<TwilioTaskRouterRepository>(
      instanceName: "TwilioTaskRouterRepositoryImpl")) {
    locator.registerSingleton<TwilioTaskRouterRepository>(
        TwilioTaskRouterRepositoryImpl(),
        instanceName: "TwilioTaskRouterRepositoryImpl");
  }
  // Twilio Monitor
  if (!locator.isRegistered<TwilioMonitorRepository>(
      instanceName: "TwilioMonitorRepositoryImpl")) {
    locator.registerSingleton<TwilioMonitorRepository>(
        TwilioMonitorRepositoryImpl(),
        instanceName: "TwilioMonitorRepositoryImpl");
  }
  // Twilio Serverless
  if (!locator.isRegistered<TwilioServerlessRepository>(
      instanceName: "TwilioServerlessRepositoryImpl")) {
    locator.registerSingleton<TwilioServerlessRepository>(
        TwilioServerlessRepositoryImpl(),
        instanceName: "TwilioServerlessRepositoryImpl");
  }
  // Twilio Segment
  if (!locator.isRegistered<TwilioSegmentRepository>(
      instanceName: "TwilioSegmentRepositoryImpl")) {
    locator.registerSingleton<TwilioSegmentRepository>(
        TwilioSegmentRepositoryImpl(),
        instanceName: "TwilioSegmentRepositoryImpl");
  }
}

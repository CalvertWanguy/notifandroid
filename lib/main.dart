import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

@pragma('vm:entry-point')
void notificationTapCallback(NotificationResponse notificationResponse) {
  debugPrint('Notifikasyon tap: ${notificationResponse.payload}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  
  const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
  const DarwinInitializationSettings initializationSettingsDarwin = DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsDarwin,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: notificationTapCallback,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Notification Lab',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const NotificationDemo(),
    );
  }
}

class NotificationDemo extends StatefulWidget {
  const NotificationDemo({super.key});
  @override
  State<NotificationDemo> createState() => _NotificationDemoState();
}

class _NotificationDemoState extends State<NotificationDemo> {
  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidImplementation?.requestNotificationsPermission();
  }

  Future<void> _showImmediateNotification() async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'immediate_channel',
      'Notifikasyon Imedyat',
      importance: Importance.max,
      priority: Priority.high,
    );
    await flutterLocalNotificationsPlugin.show(
      1,
      'Notifikasyon Imedyat',
      'Mesaj sa a paret touswit le ou peze bouton an',
      const NotificationDetails(android: androidDetails),
    );
  }

  Future<void> _showScheduledNotification() async {
    await flutterLocalNotificationsPlugin.zonedSchedule(
      2,
      'Notifikasyon Pwograme',
      'Mesaj sa a paret apre 5 segonn',
      tz.TZDateTime.from(DateTime.now().add(const Duration(seconds: 5)), tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'scheduled_channel',
          'Notifikasyon Pwograme',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> _showRepeatingNotification() async {
    await flutterLocalNotificationsPlugin.periodicallyShow(
      3,
      'Notifikasyon Repete',
      'Sa ap repete chak minit jiskaske ou kansele li',
      RepeatInterval.everyMinute,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'repeating_channel',
          'Notifikasyon Repete',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  Future<void> _showBigTextNotification() async {
    const BigTextStyleInformation bigTextStyle = BigTextStyleInformation(
      'Sa se yon egzanp BigTextStyle ak yon mesaj ki long anpil pou montre kijan Flutter ka afiche kontni ki pran anpil espas nan yon notifikasyon. Ou ka mete tout detay ou vle la a epi itilizate a ap kapab dewoule li pou li tout mesaj la nèt.',
      contentTitle: 'Notifikasyon ak Tèks Long',
      summaryText: 'Plis enfomasyon',
    );
    await flutterLocalNotificationsPlugin.show(
      4,
      'Big Text Style',
      'Peze pou ou we tout mesaj la',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'bigtext_channel',
          'Big Text Style',
          styleInformation: bigTextStyle,
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Notification Lab')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildButton('Notifikasyon Imedya', 'Paret touswit le bouton an peze', _showImmediateNotification, Colors.blue),
            const SizedBox(height: 20),
            _buildButton('Notifikasyon Pwograme', 'Paret apre yon dele 5 segonn', _showScheduledNotification, Colors.green),
            const SizedBox(height: 20),
            _buildButton('Notifikasyon Repete', 'Repete chak minit otomatikman', _showRepeatingNotification, Colors.orange),
            const SizedBox(height: 20),
            _buildButton('Notifikasyon Tèks Long', 'Itilize BigTextStyle pou mesaj long', _showBigTextNotification, Colors.red),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(String title, String desc, VoidCallback action, Color color) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: action,
          style: ElevatedButton.styleFrom(backgroundColor: color, minimumSize: const Size(double.infinity, 50)),
          child: Text(title, style: const TextStyle(color: Colors.white)),
        ),
        Text(desc, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
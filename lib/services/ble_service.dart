import 'dart:async';
import 'dart:math';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BleService {
  static final BleService _instance = BleService._internal();
  factory BleService() => _instance;
  BleService._internal();

  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _dataCharacteristic;
  StreamSubscription? _scanSubscription;
  StreamSubscription? _notificationSubscription;
  Timer? _mockTimer;

  // Stream controllers
  final _connectionStateController = StreamController<BluetoothConnectionState>.broadcast();
  final _dataController = StreamController<String>.broadcast();
  
  // Public streams
  Stream<BluetoothConnectionState> get connectionStateStream => _connectionStateController.stream;
  Stream<String> get dataStream => _dataController.stream;
  Stream<List<ScanResult>> get scanResults => FlutterBluePlus.scanResults;

  bool _isMocking = false;
  bool get isMocking => _isMocking;
  bool get isConnected => _connectedDevice != null;
  BluetoothDevice? get connectedDevice => _connectedDevice;

  // UUIDs (Replace with your ESP32 UUIDs)
  final String SERVICE_UUID = "4fafc201-1fb5-459e-8fcc-c5c9c331914b";
  final String CHARACTERISTIC_UUID = "beb5483e-36e1-4688-b7f5-ea07361b26a8";

  // --- BLE ACTIONS ---

  Future<void> startScan() async {
    if (_isMocking) return; // Don't scan in mock mode
    // Stop any existing scan
    if (FlutterBluePlus.isScanningNow) {
     await FlutterBluePlus.stopScan();
    }
    
    // Start scanning
    try {
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 10));
    } catch (e) {
      print("Error starting scan: $e");
    }
  }

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
  }

  Future<void> connect(BluetoothDevice device) async {
    // Stop mocking if we connect to real device
    stopMockData();
    
    try {
      await device.connect();
      _connectedDevice = device;
      
      // Update state
      _connectionStateController.add(BluetoothConnectionState.connected);

      // Discover services
      await _discoverServices(device);
      
      // Listen to device state to handle disconnects
      device.connectionState.listen((state) {
        _connectionStateController.add(state);
        if (state == BluetoothConnectionState.disconnected) {
           _connectedDevice = null;
           _notificationSubscription?.cancel();
        }
      });
      
    } catch (e) {
      print("Connection error: $e");
      disconnect();
    }
  }

  Future<void> _discoverServices(BluetoothDevice device) async {
    List<BluetoothService> services = await device.discoverServices();
    for (var service in services) {
       // Look for our service usually, but for reliability we just look for notify char
       for (var characteristic in service.characteristics) {
         if (characteristic.properties.notify) {
           // Found a notify characteristic, let's subscribe
           _dataCharacteristic = characteristic;
           await characteristic.setNotifyValue(true);
           _notificationSubscription = characteristic.lastValueStream.listen((value) {
             // Convert bytes to string (assuming ASCII payload)
             String data = String.fromCharCodes(value);
             _dataController.add(data);
           });
           
           print("Subscribed to ${characteristic.uuid}");
           break; 
         }
       }
    }
  }

  Future<void> disconnect() async {
    if (_isMocking) {
      stopMockData();
      return;
    }
    await _connectedDevice?.disconnect();
    _connectedDevice = null;
  }

  // --- MOCK LOGIC FOR DEMO ---
  
  void startMockData() {
    if (_connectedDevice != null) return; // Don't mock if real connected
    
    _isMocking = true;
    _connectionStateController.add(BluetoothConnectionState.connected);
    
    // Simulate incoming data packets every 1 second
    _mockTimer?.cancel();
    _mockTimer = Timer.periodic(const Duration(milliseconds: 1000), (timer) {
      // Simulate sensor data: Flex1, Flex2, Flex3, Flex4, Flex5, AccX, AccY, AccZ
      // Format: "90,90,90,90,90,0.5,9.8,1.2"
      
      String packet = _generateMockPacket();
      _dataController.add(packet);
    });
  }
  
  String _generateMockPacket() {
    int rand = Random().nextInt(100);
    
    // 30% chance of HELLO (All fingers open)
    if (rand < 30) {
      return "90,92,95,91,89,0.0,9.8,0.0"; 
    }
    // 30% chance of YES (Fist + Pitch)
    else if (rand < 60) {
      return "10,12,15,11,10,0.0,-5.0,8.0";
    }
    // 30% chance of NO (Fist + Yaw)
    else if (rand < 90) {
      return "10,15,10,12,14,8.0,0.0,0.0";
    }
    // 10% Noise/Rest
    else {
      return "45,45,45,45,45,0.0,9.8,0.0";
    }
  }

  void stopMockData() {
    _isMocking = false;
    _mockTimer?.cancel();
    _connectionStateController.add(BluetoothConnectionState.disconnected);
  }
}

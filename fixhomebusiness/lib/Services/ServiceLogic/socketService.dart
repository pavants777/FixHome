import 'package:fixhomebusiness/Constant/appUrls.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:fixhomebusiness/Services/Providers/servicesProvider.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;

  late IO.Socket socket;
  late RequestProvider serviceRequestProvider;

  SocketService._internal() {
    socket = IO.io(
      AppUrls.backendUrl,
      IO.OptionBuilder()
          .setTransports(['websocket']) 
          .disableAutoConnect()          
          .setTimeout(5000)
          .build(),
    );
    _initializeSocketListeners();
  }

  void connect() {
    if (!socket.connected) {
      socket.connect();
    }
  }
  void disconnect() {
    if (socket.connected) {
      socket.disconnect();
    }
  }

  void setProvider(RequestProvider provider) {
    serviceRequestProvider = provider;
  }

  void _initializeSocketListeners() {
    socket.onConnect((_) {
      print('✅ Connected to server');
    });

    socket.onDisconnect((_) {
      print('❌ Disconnected from server');
    });

    socket.onError((data) {
      print('⚠️ Socket error: $data');
    });

    socket.onConnectError((data) {
      print('❌ Connection error: $data');
    });

    socket.on('nearby-requests', (data) async {
      serviceRequestProvider.clearRequests();
      print(data);
      await serviceRequestProvider.addListReq(data);
    });
  }

  void registerBusiness({
    required int id,
    required double latitude,
    required double longitude,
  }) {
    final data = {
      'id' : id,
      'latitude' : latitude,
      'longitude' : longitude,
    };
    socket.emit('register-business', data);
  }

  void getNearBusiness({required int id}){
    final data = {'id' : id};
    socket.emit('get-near-business', data);
  }

  void unregisterBusiness({
    required int id,
  }){
    print('function called');
    final data = {
       'id' : id
    };
    socket.emit('unregister-business', data);
  }
  
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:io' show Platform;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_flutter/data/local/db.dart';
import 'package:pos_flutter/data/repository/product_repository.dart';
import 'package:pos_flutter/data/repository/sale_repository.dart';
import 'package:pos_flutter/data/sync/sync_service.dart';
import 'package:pos_flutter/logic/product_bloc.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/ui/pos/pos_screen.dart';
import 'package:http/http.dart' as http;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Inicializar Base de Datos Local (SQLite/Drift)
  final database = AppDatabase();

  // 2. Inicializar Repositorios
  final productRepository = ProductRepository(database);
  final saleRepository = SaleRepository(database);

  // 3. Determinar URL del backend según plataforma
  String baseUrl = 'http://localhost:8080';
  if (!kIsWeb && Platform.isAndroid) {
    baseUrl = 'http://10.0.2.2:8080'; // IP para el emulador de Android
  }

  // 4. Inicializar Sync Service
  final syncService = SyncService(
    saleRepository,
    productRepository,
    baseUrl: baseUrl,
    client: http.Client(),
  );

  syncService.startSync();

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: database),
        RepositoryProvider.value(value: productRepository),
        RepositoryProvider.value(value: saleRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                ProductBloc(productRepository)..add(LoadProducts()),
          ),
          BlocProvider(
            create: (context) => SaleBloc(
              repository: saleRepository,
              productRepository: productRepository,
            ),
          ),
        ],
        child: const EcosistemaPOSApp(),
      ),
    ),
  );
}

class EcosistemaPOSApp extends StatelessWidget {
  const EcosistemaPOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ecosistema POS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const PosScreen(),
    );
  }
}

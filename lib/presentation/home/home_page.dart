import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/publicaciones_provider.dart';
import '../../data/models/publicacion_model.dart';
import '../../data/services/banner_service.dart';
import 'package:clubamgj/core/widgets/safe_network_image.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  VoidCallback? _bannerListener;

  String nombreUsuario = 'Usuario';

  @override
  void initState() {
    super.initState();

    _cargarUsuario();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider =
          Provider.of<PublicacionesProvider>(context, listen: false);
      provider.fetchPublicaciones();
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();

    _bannerListener = () {
      if (mounted) setState(() {});
    };

    BannerService.instance.init().then((_) {
      if (mounted) setState(() {});
      BannerService.instance.bannerUrlNotifier.addListener(_bannerListener!);
    });
  }

  Future<void> _cargarUsuario() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      nombreUsuario = prefs.getString('nombreUsuario') ?? 'Usuario';
    });
  }

  @override
  void dispose() {
    if (_bannerListener != null) {
      BannerService.instance.bannerUrlNotifier.removeListener(_bannerListener!);
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final publicacionesProvider = Provider.of<PublicacionesProvider>(context);
    final publicaciones = publicacionesProvider.publicaciones;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFE3F7FB),
      drawer: _buildDrawer(context),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE3F7FB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.blueAccent),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: Image.asset(
          'lib/assets/logos/logo_club.png',
          height: 64,
        ),
        centerTitle: true,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: publicacionesProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : publicacionesProvider.error != null
                  ? Center(
                      child: Text(
                        publicacionesProvider.error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (BannerService.instance.bannerUrlNotifier.value !=
                                null &&
                            BannerService.instance.bannerUrlNotifier.value!
                                .isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SafeNetworkImage(
                                BannerService
                                    .instance.bannerUrlNotifier.value!,
                                height: 140,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ...publicaciones.map((pub) => _buildCard(pub)),
                        const SizedBox(height: 100),
                      ],
                    ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: _buildBottomButtons(context),
        ),
      ),
    );
  }

  Widget _buildCard(PublicacionModel pub) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.only(bottom: 20),
      elevation: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pub.imagenUrl.isNotEmpty)
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(15)),
              child: SafeNetworkImage(
                pub.imagenUrl,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Text(
              pub.titulo,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.blueAccent,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4),
            child: Text(
              pub.descripcion,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ),
          if (pub.fecha != null)
            Padding(
              padding: const EdgeInsets.only(left: 12, bottom: 10),
              child: Text(
                pub.fecha!,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton(
          onPressed: () => context.push('/emisor'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orangeAccent,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            "LuxDei AM",
            style: TextStyle(color: Colors.white),
          ),
        ),
        ElevatedButton(
          onPressed: () => context.push('/aportes'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            "Aportes",
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFFE3F7FB),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.blueAccent),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person,
                    size: 40,
                    color: Colors.blueAccent,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  nombreUsuario,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home, color: Colors.blueAccent),
            title: const Text("Inicio"),
            onTap: () => context.go('/home'),
          ),
          ListTile(
            leading:
                const Icon(Icons.monetization_on, color: Colors.blueAccent),
            title: const Text("Movimientos"),
            onTap: () => context.push('/movimientos'),
          ),
          ListTile(
            leading:
                const Icon(Icons.videogame_asset, color: Colors.blueAccent),
            title: const Text("Juegos"),
            onTap: () => context.push('/juegos'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.contact_support, color: Colors.green),
            title: const Text("Contactarnos"),
            onTap: () {
              Navigator.pop(context);
              context.push('/emisor');
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text("Cerrar sesión"),
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();

              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
        ],
      ),
    );
  }
}
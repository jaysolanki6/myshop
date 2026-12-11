import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import 'app_theme.dart';
import 'product_view.dart';
import 'employee_viwe.dart';
import 'Singin.dart';

class Desborad extends StatefulWidget {
  const Desborad({super.key});

  @override
  State<Desborad> createState() => _DesboradState();
}

class _DesboradState extends State<Desborad> {
  String userName = "Admin";
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  // Load user name from SharedPreferences
  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      userName = prefs.getString('userName') ?? "Admin";
      isLoading = false;
    });
  }

  // Navigation Methods
  void _openInventory() {
    // Navigates to billing mode (isManagement: false)
    Navigator.push(context, MaterialPageRoute(builder: (context) => const ProductView(isManagement: false)));
  }

  void _openProductManagement() {
    // Navigates to management mode (isManagement: true)
    Navigator.push(context, MaterialPageRoute(builder: (context) => const ProductView(isManagement: true)));
  }

  void _openEmployees() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const employee_viwe()));
  }

  // Logout logic with glassmorphic dialog
  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: AlertDialog(
          backgroundColor: Colors.white.withAlpha(200),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          title: const Text("Sign Out", style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text("Are you sure you want to exit your management session?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel", style: TextStyle(color: AppTheme.subTextColor)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentColor,
                minimumSize: const Size(100, 40),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Logout", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );

    if (confirm != true || !mounted) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const Signin(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // PERFORMANCE: Optimized background with RepaintBoundary
          RepaintBoundary(
            child: Container(decoration: const BoxDecoration(color: AppTheme.backgroundColor)),
          ),
          
          // Decorative Liquid Elements wrapped in RepaintBoundary
          RepaintBoundary(
            child: Stack(
              children: [
                Positioned(
                  top: -60,
                  right: -30,
                  child: _buildBubble(220, AppTheme.primaryColor.withAlpha(20)),
                ),
                Positioned(
                  bottom: 100,
                  left: -40,
                  child: _buildBubble(180, AppTheme.secondaryColor.withAlpha(20)),
                ),
              ],
            ),
          ),

          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Liquid Glass Header
              SliverAppBar(
                expandedHeight: 250,
                floating: false,
                pinned: true,
                elevation: 0,
                automaticallyImplyLeading: false,
                backgroundColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  background: ClipRRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppTheme.primaryColor.withAlpha(40),
                              Colors.white.withAlpha(10),
                            ],
                          ),
                        ),
                        child: SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const LiquidGlassCard(
                                      borderRadius: 16,
                                      blur: 5,
                                      opacity: 0.2,
                                      padding: EdgeInsets.all(10),
                                      useBlur: false, 
                                      child: Icon(Icons.dashboard_rounded, color: AppTheme.primaryColor, size: 24),
                                    ),
                                    IconButton(
                                      onPressed: _logout,
                                      icon: const Icon(Icons.logout_rounded, color: AppTheme.primaryColor),
                                      tooltip: "Logout",
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  "Welcome,",
                                  style: TextStyle(
                                    color: AppTheme.textColor.withAlpha(150),
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                isLoading
                                    ? const SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : Text(
                                        userName,
                                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                          fontSize: 34,
                                          color: AppTheme.primaryColor,
                                        ),
                                      ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryColor.withAlpha(20),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: AppTheme.primaryColor.withAlpha(40)),
                                  ),
                                  child: const Text(
                                    "Shop Administrator",
                                    style: TextStyle(color: AppTheme.primaryColor, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 30, 24, 100),
                  child: AnimationLimiter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Management Hub",
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 24),
                        
                        // Action Cards with staggered animation
                        _staggeredItem(
                          index: 0,
                          child: _buildActionCard(
                            title: "Product Management12",
                            subtitle: "Add, update and remove items",
                            icon: Icons.inventory_2_rounded,
                            color: AppTheme.primaryColor,
                            onTap: _openProductManagement,
                          ),
                        ),
                        const SizedBox(height: 18),
                        _staggeredItem(
                          index: 1,
                          child: _buildActionCard(
                            title: "Employee Management",
                            subtitle: "Manage staff and permissions",
                            icon: Icons.people_alt_rounded,
                            color: AppTheme.secondaryColor,
                            onTap: _openEmployees,
                          ),
                        ),
                        const SizedBox(height: 18),
                        _staggeredItem(
                          index: 2,
                          child: _buildActionCard(
                            title: "Generate Bill",
                            subtitle: "Create customer invoice",
                            icon: Icons.receipt_long_rounded,
                            color: Colors.green,
                            onTap: _openInventory,
                          ),
                        ),

                        const SizedBox(height: 40),
                        
                        // Summary Banner
                        _staggeredItem(
                          index: 3,
                          child: LiquidGlassCard(
                            blur: 20,
                            opacity: 0.1,
                            useBlur: false, 
                            padding: const EdgeInsets.all(24),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: const BoxDecoration(
                                    color: Color(0x1A007AFF), 
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.auto_graph_rounded, color: AppTheme.primaryColor),
                                ),
                                const SizedBox(width: 16),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Business Insight",
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        "Real-time tracking enabled. Shop systems synchronized.",
                                        style: TextStyle(color: AppTheme.subTextColor, fontSize: 13, height: 1.4),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBubble(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _staggeredItem({required int index, required Widget child}) {
    return AnimationConfiguration.staggeredList(
      position: index,
      duration: const Duration(milliseconds: 400),
      child: SlideAnimation(
        verticalOffset: 30.0,
        child: FadeInAnimation(child: child),
      ),
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return LiquidGlassCard(
      blur: 25,
      opacity: 0.6,
      useBlur: false, 
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withAlpha(180)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: color.withAlpha(60), blurRadius: 12, offset: const Offset(0, 6))
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textColor),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 13, color: AppTheme.subTextColor, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: AppTheme.subTextColor.withAlpha(80), size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

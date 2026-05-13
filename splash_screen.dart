import 'package:flutter/material.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1000),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();

    Future.delayed(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Opacity(
              opacity: _fadeAnimation.value,
              child: Transform.translate(
                offset: Offset(0, _slideAnimation.value),
                child: child,
              ),
            );
          },
          child: Column(
            children: [

              // ── Top blue arc banner ──
              Container(
                width: double.infinity,
                height: 260,
                decoration: BoxDecoration(
                  color: Color(0xFF1A3A8F),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(60),
                    bottomRight: Radius.circular(60),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/urentlogo.png',
                      width: 180,
                      height: 180,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
              ),

              SizedBox(height: 50),

              // ── App name ──
              Text(
                "URent",
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A3A8F),
                  letterSpacing: 2,
                ),
              ),

              SizedBox(height: 8),

              Text(
                "Urent Systems Solutions UG",
                style: TextStyle(
                  fontSize: 15,
                  color: Color(0xFF1A3A8F).withOpacity(0.6),
                  letterSpacing: 1.5,
                ),
              ),

              SizedBox(height: 16),

              // ── Divider pill ──
              Container(
                width: 50,
                height: 4,
                decoration: BoxDecoration(
                  color: Color(0xFF1A3A8F),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              SizedBox(height: 16),

              Text(
                "Smart Rental. Seamless Management.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  letterSpacing: 0.8,
                ),
              ),

              Spacer(),

              // ── Loading bar ──
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 60),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        backgroundColor: Color(0xFF1A3A8F).withOpacity(0.12),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF1A3A8F),
                        ),
                        minHeight: 4,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Loading, please wait...",
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 30),

              Text(
                "© 2026 URent System Solutions UG  •  v1.0.0",
                style: TextStyle(
                  color: Colors.grey[350],
                  fontSize: 11,
                ),
              ),

              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
/*import 'package:flutter/material.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          "URent",
          style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}*/
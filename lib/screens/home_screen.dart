import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'books_screen.dart';
import '../services/book_service.dart'; // ADICIONE ESTA LINHA

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    return MultiProvider(
      // ✅ ADICIONE MultiProvider
      providers: [
        Provider<BookService>(create: (_) => BookService()),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text('Minha Biblioteca'),
          backgroundColor: Colors.purple,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: Icon(Icons.logout),
              onPressed: () async {
                try {
                  await authService.logout();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erro ao fazer logout: $e')),
                  );
                }
              },
            ),
          ],
        ),
        body: BooksScreen(), // ✅ TROQUEI o conteúdo pela tela de livros
      ),
    );
  }
}

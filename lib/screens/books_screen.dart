import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/book.dart';
import '../services/book_service.dart';
import 'book_form_screen.dart';

class BooksScreen extends StatefulWidget {
  @override
  _BooksScreenState createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  List<Book> _books = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final bookService = Provider.of<BookService>(context, listen: false);
      final books = await bookService.getBooks();
      setState(() {
        _books = books;
      });
    } catch (e) {
      print('Erro ao carregar livros: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao carregar livros: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _navigateToBookForm([Book? book]) async {
    final bookService = Provider.of<BookService>(context, listen: false);

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookFormScreen(
          book: book,
          bookService: bookService, // ✅ PASSA O SERVICE COMO PARÂMETRO
        ),
      ),
    );

    if (result == true) {
      _loadBooks();
    }
  }

  void _deleteBook(Book book) async {
    final confirmed = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Excluir Livro'),
        content: Text('Tem certeza que deseja excluir "${book.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Excluir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final bookService = Provider.of<BookService>(context, listen: false);
        await bookService.deleteBook(book.id!);
        _loadBooks();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Livro excluído com sucesso!')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao excluir livro: $e')),
        );
      }
    }
  }

  Widget _buildBookCard(Book book) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 0),
      child: ListTile(
        leading: Icon(Icons.book, color: _getRatingColor(book.rating)),
        title: Text(
          book.title,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (book.author != null) Text('Autor: ${book.author}'),
            Text('Início: ${_formatDate(book.startDate)}'),
            if (book.endDate != null)
              Text('Fim: ${_formatDate(book.endDate!)}'),
            Row(
              children: [
                ...List.generate(book.rating,
                    (index) => Icon(Icons.star, size: 16, color: Colors.amber)),
                ...List.generate(
                    5 - book.rating,
                    (index) =>
                        Icon(Icons.star_border, size: 16, color: Colors.grey)),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, color: Colors.blue),
                  SizedBox(width: 8),
                  Text('Editar'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Excluir'),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'edit') {
              _navigateToBookForm(book);
            } else if (value == 'delete') {
              _deleteBook(book);
            }
          },
        ),
        onTap: () => _navigateToBookForm(book),
      ),
    );
  }

  Color _getRatingColor(int rating) {
    switch (rating) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.yellow[700]!;
      case 4:
        return Colors.lightGreen;
      case 5:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Meus Livros'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadBooks,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _books.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.menu_book, size: 80, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'Nenhum livro cadastrado',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Toque no botão + para adicionar seu primeiro livro!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadBooks,
                  child: ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: _books.length,
                    itemBuilder: (context, index) =>
                        _buildBookCard(_books[index]),
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToBookForm(),
        child: Icon(Icons.add),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
    );
  }
}

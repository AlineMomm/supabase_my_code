import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/book.dart';
import '../services/book_service.dart';

class BookFormScreen extends StatefulWidget {
  final Book? book;
  final BookService bookService; // ✅ RECEBE O SERVICE COMO PARÂMETRO

  const BookFormScreen({
    Key? key,
    this.book,
    required this.bookService, // ✅ OBRIGATÓRIO
  }) : super(key: key);

  @override
  _BookFormScreenState createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _reviewController = TextEditingController();

  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  int _rating = 3;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    if (widget.book != null) {
      _titleController.text = widget.book!.title;
      _authorController.text = widget.book!.author ?? '';
      _reviewController.text = widget.book!.review ?? '';
      _startDate = widget.book!.startDate;
      _endDate = widget.book!.endDate;
      _rating = widget.book!.rating;
    }
  }

  Future<void> _selectStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  Future<void> _selectEndDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: _startDate,
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _endDate) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  Future<void> _saveBook() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final supabase = Supabase.instance.client;
      final currentUser = supabase.auth.currentUser;

      final book = Book(
        id: widget.book?.id,
        title: _titleController.text.trim(),
        author: _authorController.text.trim().isEmpty
            ? null
            : _authorController.text.trim(),
        startDate: _startDate,
        endDate: _endDate,
        rating: _rating,
        review: _reviewController.text.trim().isEmpty
            ? null
            : _reviewController.text.trim(),
        userId: currentUser!.id,
        createdAt: widget.book?.createdAt ?? DateTime.now(),
      );

      if (widget.book == null) {
        await widget.bookService.addBook(book); // ✅ USA O SERVICE PASSADO
      } else {
        await widget.bookService.updateBook(book); // ✅ USA O SERVICE PASSADO
      }

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar livro: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildRatingStars() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        return IconButton(
          icon: Icon(
            index < _rating ? Icons.star : Icons.star_border,
            color: Colors.amber,
            size: 32,
          ),
          onPressed: () {
            setState(() {
              _rating = index + 1;
            });
          },
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book == null ? 'Cadastrar Livro' : 'Editar Livro'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _isLoading ? null : _saveBook,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Título
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Título do Livro *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.book),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, digite o título do livro';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Autor
              TextFormField(
                controller: _authorController,
                decoration: InputDecoration(
                  labelText: 'Autor (opcional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              SizedBox(height: 16),

              // Data de Início
              ListTile(
                leading: Icon(Icons.calendar_today, color: Colors.blue),
                title: Text('Início da Leitura'),
                subtitle: Text(
                    '${_startDate.day}/${_startDate.month}/${_startDate.year}'),
                trailing: Icon(Icons.arrow_drop_down),
                onTap: _selectStartDate,
              ),
              SizedBox(height: 8),

              // Data de Fim
              ListTile(
                leading: Icon(Icons.calendar_today, color: Colors.green),
                title: Text('Fim da Leitura (opcional)'),
                subtitle: Text(_endDate == null
                    ? 'Não definido'
                    : '${_endDate!.day}/${_endDate!.month}/${_endDate!.year}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_endDate != null)
                      IconButton(
                        icon: Icon(Icons.clear, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            _endDate = null;
                          });
                        },
                      ),
                    Icon(Icons.arrow_drop_down),
                  ],
                ),
                onTap: _selectEndDate,
              ),
              SizedBox(height: 16),

              // Avaliação com Estrelas
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'Avaliação',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      _buildRatingStars(),
                      SizedBox(height: 8),
                      Text(
                        '$_rating estrela${_rating > 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),

              // Resenha
              TextFormField(
                controller: _reviewController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Resenha (opcional)',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              SizedBox(height: 24),

              // Botão Salvar
              _isLoading
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _saveBook,
                      child: Text(
                        widget.book == null
                            ? 'Cadastrar Livro'
                            : 'Atualizar Livro',
                        style: TextStyle(fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, 50),
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _reviewController.dispose();
    super.dispose();
  }
}

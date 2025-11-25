import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/book.dart';

class BookService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Adicionar novo livro
  Future<void> addBook(Book book) async {
    try {
      await _supabase.from('books').insert({
        'title': book.title,
        'author': book.author,
        'start_date': book.startDate.toIso8601String(),
        'end_date': book.endDate?.toIso8601String(),
        'rating': book.rating,
        'review': book.review,
        'user_id': book.userId,
        'created_at': book.createdAt.toIso8601String(),
      });
    } catch (e) {
      print('❌ Erro ao adicionar livro: $e');
      rethrow;
    }
  }

  // Buscar livros do usuário
  Future<List<Book>> getBooks() async {
    try {
      final response = await _supabase
          .from('books')
          .select()
          .eq('user_id', _supabase.auth.currentUser!.id)
          .order('created_at', ascending: false);

      final books = (response as List).map((data) {
        return Book.fromMap(data, data['id']);
      }).toList();

      return books;
    } catch (e) {
      print('❌ Erro ao buscar livros: $e');
      return [];
    }
  }

  // Atualizar livro
  Future<void> updateBook(Book book) async {
    try {
      await _supabase.from('books').update({
        'title': book.title,
        'author': book.author,
        'start_date': book.startDate.toIso8601String(),
        'end_date': book.endDate?.toIso8601String(),
        'rating': book.rating,
        'review': book.review,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', book.id!);
    } catch (e) {
      print('❌ Erro ao atualizar livro: $e');
      rethrow;
    }
  }

  // Excluir livro
  Future<void> deleteBook(String bookId) async {
    try {
      await _supabase.from('books').delete().eq('id', bookId);
    } catch (e) {
      print('❌ Erro ao excluir livro: $e');
      rethrow;
    }
  }
}

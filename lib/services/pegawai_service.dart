import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path/path.dart' as path;
import '../models/pegawai_model.dart';
import '../supabase_config.dart';

class PegawaiService {
  final _supabase = Supabase.instance.client;

  Future<List<Pegawai>> getAll() async {
    final response = await _supabase
        .from('tb_pegawai')
        .select()
        .order('id', ascending: false);
    return (response as List).map((e) => Pegawai.fromJson(e)).toList();
  }

  Future<void> insert(Pegawai pegawai) async {
    await _supabase.from('tb_pegawai').insert(pegawai.toJson());
  }

  Future<void> update(Pegawai pegawai) async {
    await _supabase
        .from('tb_pegawai')
        .update(pegawai.toJson())
        .eq('id', pegawai.id!);
  }

  Future<void> delete(int id) async {
    await _supabase.from('tb_pegawai').delete().eq('id', id);
  }

  Future<String?> uploadFoto(File file, {Uint8List? webBytes}) async {
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}${path.extension(file.path)}';

    if (kIsWeb && webBytes != null) {
      await _supabase.storage
          .from(SupabaseConfig.bucketName)
          .uploadBinary(fileName, webBytes);
    } else {
      await _supabase.storage
          .from(SupabaseConfig.bucketName)
          .upload(fileName, file);
    }

    final url = _supabase.storage
        .from(SupabaseConfig.bucketName)
        .getPublicUrl(fileName);
    return url;
  }

  Future<void> deleteFoto(String fotoUrl) async {
    final fileName = fotoUrl.split('/').last;
    await _supabase.storage.from(SupabaseConfig.bucketName).remove([fileName]);
  }
}

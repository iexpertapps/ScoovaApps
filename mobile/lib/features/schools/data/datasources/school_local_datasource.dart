import 'package:sqflite/sqflite.dart';
import '../../../../core/storage/database_helper.dart';
import '../../domain/entities/school.dart';
import '../models/school_dto.dart';

/// Local data source for schools (SQLite cache)
abstract class SchoolLocalDataSource {
  Future<School?> getSchoolById(String id);
  Future<List<School>> getCachedSchools();
  Future<void> cacheSchool(School school);
  Future<void> cacheSchools(List<School> schools);
  Future<void> clearCache();
}

class SchoolLocalDataSourceImpl implements SchoolLocalDataSource {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  
  @override
  Future<School?> getSchoolById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'schools',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    
    if (maps.isEmpty) return null;
    
    return _mapToSchool(maps.first);
  }
  
  @override
  Future<List<School>> getCachedSchools() async {
    final db = await _dbHelper.database;
    final maps = await db.query('schools', orderBy: 'cached_at DESC');
    
    return maps.map((map) => _mapToSchool(map)).whereType<School>().toList();
  }
  
  @override
  Future<void> cacheSchool(School school) async {
    final db = await _dbHelper.database;
    final dto = SchoolDTO.fromEntity(school);
    final json = dto.toJson();
    
    await db.insert(
      'schools',
      {
        ...json,
        'cached_at': DateTime.now().toIso8601String(),
        'programs': json['programs']?.join(','),
        'facilities': json['facilities']?.join(','),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  @override
  Future<void> cacheSchools(List<School> schools) async {
    final db = await _dbHelper.database;
    final batch = db.batch();
    
    for (final school in schools) {
      final dto = SchoolDTO.fromEntity(school);
      final json = dto.toJson();
      
      batch.insert(
        'schools',
        {
          ...json,
          'cached_at': DateTime.now().toIso8601String(),
          'programs': json['programs']?.join(','),
          'facilities': json['facilities']?.join(','),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    
    await batch.commit(noResult: true);
  }
  
  @override
  Future<void> clearCache() async {
    final db = await _dbHelper.database;
    await db.delete('schools');
  }
  
  School? _mapToSchool(Map<String, dynamic> map) {
    try {
      return School(
        id: map['id'] as String,
        name: map['name'] as String,
        city: map['city'] as String?,
        country: map['country'] as String?,
        latitude: map['latitude'] as double?,
        longitude: map['longitude'] as double?,
        averageRating: map['average_rating'] as double?,
        reviewsCount: map['reviews_count'] as int? ?? 0,
        imageUrl: map['image_url'] as String?,
        description: map['description'] as String?,
        website: map['website'] as String?,
        email: map['email'] as String?,
        phone: map['phone'] as String?,
        programs: (map['programs'] as String?)?.split(',').where((s) => s.isNotEmpty).toList(),
        facilities: (map['facilities'] as String?)?.split(',').where((s) => s.isNotEmpty).toList(),
        status: map['status'] as String? ?? 'active',
        createdAt: map['created_at'] != null ? DateTime.parse(map['created_at']) : null,
        updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at']) : null,
      );
    } catch (e) {
      return null;
    }
  }
}

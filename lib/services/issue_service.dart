import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import '../models/issue_model.dart';
import '../models/issue_update_model.dart';

class IssueService {
  final _supabase = Supabase.instance.client;

  // Get issues assigned to the current worker
  Future<List<IssueModel>> getAssignedIssues(String workerId) async {
    try {
      final response = await _supabase
          .from('issues')
          .select()
          .eq('assigned_to', workerId)
          .order('created_at', ascending: false);
      
      return (response as List)
          .map((data) => IssueModel.fromMap(data))
          .toList();
    } catch (e) {
      print('Error getting assigned issues: $e');
      return [];
    }
  }

  // Upload progress image
  Future<String?> uploadFile(XFile file, String path, String issueId) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.name}';
    final fullPath = '$path/$issueId/$fileName';
    
    try {
      final bytes = await file.readAsBytes();
      await _supabase.storage.from('sewamitr').uploadBinary(
        fullPath,
        bytes,
        fileOptions: const FileOptions(upsert: true),
      );
      return _supabase.storage.from('sewamitr').getPublicUrl(fullPath);
    } catch (e) {
      print('Upload error: $e');
      return null;
    }
  }

  // Update issue with worker progress
  Future<bool> updateIssueProgress({
    required String issueId,
    required String workerId,
    required String description,
    required List<String> imageUrls,
    required int progress,
    required String status,
  }) async {
    try {
      // Get current issue to validate progress
      final currentIssue = await _supabase
          .from('issues')
          .select('progress, user_id, category, description')
          .eq('id', issueId)
          .single();
      
      final currentProgress = currentIssue['progress'] as int? ?? 0;
      
      // Prevent backward progress
      if (progress < currentProgress) {
        print('Error: Cannot reduce progress from $currentProgress% to $progress%');
        return false;
      }

      // Save to issue_updates table for milestone tracking
      await _supabase.from('issue_updates').insert({
        'issue_id': issueId,
        'worker_id': workerId,
        'description': description,
        'image_urls': imageUrls,
        'progress': progress,
        'status': status,
        'created_at': DateTime.now().toIso8601String(),
      });

      // Update issue with new progress and status
      await _supabase
          .from('issues')
          .update({
            'status': status,
            'progress': progress,
            'updated_at': DateTime.now().toIso8601String(),
            if (status == 'completed') 'completed_at': DateTime.now().toIso8601String(),
          })
          .eq('id', issueId);

      return true;
    } catch (e) {
      print('Error updating issue progress: $e');
      return false;
    }
  }

  // Get issue by ID
  Future<IssueModel?> getIssueById(String issueId) async {
    try {
      final response = await _supabase
          .from('issues')
          .select()
          .eq('id', issueId)
          .single();
      
      return IssueModel.fromMap(response);
    } catch (e) {
      print('Error getting issue: $e');
      return null;
    }
  }

  // Get issue updates for milestone tracking
  Future<List<IssueUpdateModel>> getIssueUpdates(String issueId) async {
    try {
      final response = await _supabase
          .from('issue_updates')
          .select()
          .eq('issue_id', issueId)
          .order('created_at', ascending: true);
      
      if (response == null) return [];
      
      return (response as List)
          .map((data) => IssueUpdateModel.fromMap(data))
          .toList();
    } catch (e) {
      print('Error fetching issue updates: $e');
      return [];
    }
  }

  Future<int> getIssueUpdateCount(String issueId) async {
    try {
      final response = await _supabase
          .from('issue_updates')
          .select('id')
          .eq('issue_id', issueId);
      
      if (response == null) return 0;
      return (response as List).length;
    } catch (e) {
      return 0;
    }
  }

  // Create notification for citizen
  Future<void> createNotification({
    required String userId,
    required String issueId,
    required String title,
    required String message,
    required String type,
  }) async {
    try {
      // Create notification in database (will be delivered via Supabase realtime)
      await _supabase.from('notifications').insert({
        'user_id': userId,
        'issue_id': issueId,
        'title': title,
        'message': message,
        'type': type,
        'is_read': false,
        'created_at': DateTime.now().toIso8601String(),
      });
      
      print('✅ Notification created successfully');
    } catch (e) {
      print('Error creating notification: $e');
      rethrow;
    }
  }
}

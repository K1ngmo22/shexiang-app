import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../models/patient_record.dart';
import '../services/database_service.dart';

/// 记录详情页面
class RecordDetailScreen extends StatefulWidget {
  final PatientRecord record;

  const RecordDetailScreen({
    super.key,
    required this.record,
  });

  @override
  State<RecordDetailScreen> createState() => _RecordDetailScreenState();
}

class _RecordDetailScreenState extends State<RecordDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _notesController;
  late String _gender;
  final _dbService = DatabaseService.instance;
  
  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.record.name);
    _ageController = TextEditingController(text: widget.record.age.toString());
    _notesController = TextEditingController(text: widget.record.notes ?? '');
    _gender = widget.record.gender;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final updatedRecord = widget.record.copyWith(
        name: _nameController.text.trim(),
        gender: _gender,
        age: int.parse(_ageController.text.trim()),
        notes: _notesController.text.trim().isEmpty 
            ? null 
            : _notesController.text.trim(),
      );

      await _dbService.updateRecord(updatedRecord);

      if (mounted) {
        setState(() {
          _isEditing = false;
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('保存成功')),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    }
  }

  void _toggleEdit() {
    setState(() {
      if (_isEditing) {
        // 取消编辑，恢复原值
        _nameController.text = widget.record.name;
        _ageController.text = widget.record.age.toString();
        _notesController.text = widget.record.notes ?? '';
        _gender = widget.record.gender;
      }
      _isEditing = !_isEditing;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');

    return Scaffold(
      appBar: AppBar(
        title: const Text('记录详情'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _toggleEdit,
              tooltip: '编辑',
            )
          else ...[
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _isLoading ? null : _toggleEdit,
              tooltip: '取消',
            ),
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _isLoading ? null : _saveChanges,
              tooltip: '保存',
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 舌象图片
              Card(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(widget.record.imagePath),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 300,
                        color: Colors.grey[300],
                        child: const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            size: 64,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 患者信息卡片
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.person, color: Colors.blue),
                          const SizedBox(width: 8),
                          Text(
                            '患者信息',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                      const Divider(height: 24),

                      // 姓名
                      if (_isEditing)
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: '姓名',
                            prefixIcon: const Icon(Icons.person_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return '请输入姓名';
                            }
                            return null;
                          },
                        )
                      else
                        _buildInfoRow('姓名', widget.record.name, Icons.person_outline),
                      
                      const SizedBox(height: 16),

                      // 性别
                      if (_isEditing)
                        Row(
                          children: [
                            const Icon(Icons.wc, color: Colors.grey),
                            const SizedBox(width: 12),
                            const Text('性别：'),
                            const SizedBox(width: 16),
                            Expanded(
                              child: SegmentedButton<String>(
                                segments: const [
                                  ButtonSegment(value: '男', label: Text('男')),
                                  ButtonSegment(value: '女', label: Text('女')),
                                ],
                                selected: {_gender},
                                onSelectionChanged: (Set<String> selected) {
                                  setState(() => _gender = selected.first);
                                },
                              ),
                            ),
                          ],
                        )
                      else
                        _buildInfoRow('性别', widget.record.gender, Icons.wc),
                      
                      const SizedBox(height: 16),

                      // 年龄
                      if (_isEditing)
                        TextFormField(
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: '年龄',
                            prefixIcon: const Icon(Icons.cake),
                            suffixText: '岁',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return '请输入年龄';
                            }
                            final age = int.tryParse(value.trim());
                            if (age == null || age <= 0 || age > 150) {
                              return '请输入有效年龄';
                            }
                            return null;
                          },
                        )
                      else
                        _buildInfoRow('年龄', '${widget.record.age}岁', Icons.cake),
                      
                      const SizedBox(height: 16),

                      // 创建时间
                      _buildInfoRow(
                        '创建时间',
                        dateFormat.format(widget.record.createTime),
                        Icons.access_time,
                      ),
                      
                      const SizedBox(height: 16),

                      // 备注
                      if (_isEditing)
                        TextFormField(
                          controller: _notesController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: '备注',
                            hintText: '请输入备注信息',
                            prefixIcon: const Icon(Icons.note),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        )
                      else if (widget.record.notes != null && widget.record.notes!.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.note, size: 20, color: Colors.grey[600]),
                                const SizedBox(width: 8),
                                Text(
                                  '备注',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                widget.record.notes!,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),

              if (_isEditing) ...[
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isLoading ? null : _saveChanges,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          '保存更改',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label：',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

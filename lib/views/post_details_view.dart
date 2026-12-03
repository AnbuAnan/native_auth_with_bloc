import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme.dart';
import '../models/comment.dart';
import '../models/post.dart';
import '../repositories/post_repository.dart';

class PostDetailView extends StatefulWidget {
  const PostDetailView({super.key, required this.postId});
  final int postId;

  @override
  State<PostDetailView> createState() => _PostDetailViewState();
}

class _PostDetailViewState extends State<PostDetailView> {
  Post? _post;
  List<Comment>? _comments;
  String? _err;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final repo = context.read<PostRepository>();
      final p = await repo.getPost(widget.postId);
      final c = await repo.getComments(widget.postId);
      if (!mounted) return;
      setState(() {
        _post = p;
        _comments = c;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _err = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post')),
      body: _err != null
          ? Center(
              child:
                  Text(_err!, style: const TextStyle(color: AppColors.danger)))
          : _post == null
              ? const Center(
                  child:
                      CircularProgressIndicator(color: AppColors.primary))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.13),
                          border: Border.all(
                              color: AppColors.primary.withOpacity(0.35)),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text('POST #${_post!.id}',
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 10,
                                letterSpacing: 1.3,
                                fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(height: 12),
                      Text(_post!.title,
                          style: const TextStyle(
                              color: AppColors.text,
                              fontSize: 24,
                              height: 1.25,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      Text(_post!.body,
                          style: const TextStyle(
                              color: AppColors.textDim,
                              fontSize: 15,
                              height: 1.55)),
                      const SizedBox(height: 24),
                      const Divider(color: AppColors.border, height: 1),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          const Icon(Icons.chat_bubble_outline,
                              color: AppColors.primary, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Comments (${_comments?.length ?? 0})',
                            style: const TextStyle(
                                color: AppColors.text,
                                fontSize: 16,
                                fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_comments == null)
                        const CircularProgressIndicator(
                            color: AppColors.primary)
                      else
                        ..._comments!.map((c) => Container(
                              margin: const EdgeInsets.only(top: 10),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                border:
                                    Border.all(color: AppColors.border),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(c.name,
                                      style: const TextStyle(
                                          color: AppColors.text,
                                          fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 2),
                                  Text(c.email,
                                      style: const TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 12)),
                                  const SizedBox(height: 8),
                                  Text(c.body,
                                      style: const TextStyle(
                                          color: AppColors.textDim,
                                          height: 1.5)),
                                ],
                              ),
                            )),
                    ],
                  ),
                ),
    );
  }
}

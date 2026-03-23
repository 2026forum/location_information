import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_strings.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/services/link_validator.dart';
import '../posts_service.dart';

/// Screen to create a new post. At least one of title, content, or link required.
class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _linkController = TextEditingController();
  int _scoreLimit = -1;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  bool get _hasContent =>
      (_titleController.text.trim().isNotEmpty) ||
      (_contentController.text.trim().isNotEmpty) ||
      (_linkController.text.trim().isNotEmpty);

  String? _validateLink(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    if (LinkValidator.validateAndNormalize(v) == null) {
      return AppStrings.postValidationLinkInvalid;
    }
    return null;
  }

  String? _validateTitle(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    if (v.trim().length > PostConstraints.maxTitleLength) {
      return AppStrings.postValidationTitleTooLong;
    }
    return null;
  }

  Future<void> _submit() async {
    _errorMessage = null;
    if (!_formKey.currentState!.validate()) return;
    if (!_hasContent) {
      setState(() => _errorMessage = AppStrings.postValidationOneRequired);
      return;
    }

    var link = _linkController.text.trim();
    if (link.isNotEmpty) {
      final normalized = LinkValidator.validateAndNormalize(link);
      if (normalized == null) {
        setState(() => _errorMessage = AppStrings.postValidationLinkInvalid);
        return;
      }
      link = normalized;
    }

    setState(() => _isSubmitting = true);

    try {
      await PostsService.instance.createPost(
        title: _titleController.text.trim().isEmpty ? null : _titleController.text.trim(),
        content: _contentController.text.trim().isEmpty ? null : _contentController.text.trim(),
        link: link.isEmpty ? null : link,
        scoreLimit: _scoreLimit,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppStrings.postCreated)),
        );
        context.go(RoutePaths.feed);
      }
    } on ArgumentError catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.message ?? AppStrings.errorGeneric;
          _isSubmitting = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = AppStrings.errorGeneric;
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.navNewPost),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    AppStrings.postCreatePrompt,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                    textAlign: TextAlign.center,
                  ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: AppStrings.fieldTitle,
                  border: const OutlineInputBorder(),
                  counterText: '',
                ),
                maxLength: PostConstraints.maxTitleLength,
                validator: _validateTitle,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contentController,
                decoration: InputDecoration(
                  labelText: AppStrings.fieldContent,
                  border: const OutlineInputBorder(),
                ),
                maxLines: 4,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _linkController,
                decoration: InputDecoration(
                  labelText: AppStrings.fieldLink,
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.url,
                autocorrect: false,
                validator: _validateLink,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _scoreLimit,
                decoration: InputDecoration(
                  labelText: AppStrings.postScoreLimitLabel,
                  border: const OutlineInputBorder(),
                ),
                items: List.generate(
                  PostConstraints.scoreLimitMax - PostConstraints.scoreLimitMin + 1,
                  (i) => PostConstraints.scoreLimitMax - i,
                ).map((v) => DropdownMenuItem(value: v, child: Text('$v'))).toList(),
                onChanged: (v) => setState(() => _scoreLimit = v ?? 0),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _isSubmitting || !_hasContent ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(AppStrings.buttonCreate),
              ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/language_provider.dart';
import '../providers/history_provider.dart';
import '../providers/diagnosis_provider.dart';
import 'solution_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HistoryProvider>().loadHistory();
    });
  }

  String _formatTimestamp(String timestamp) {
    try {
      final dateTime = DateTime.parse(timestamp);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inDays == 0) {
        return DateFormat('HH:mm').format(dateTime);
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else {
        return DateFormat('MMM dd, yyyy').format(dateTime);
      }
    } catch (e) {
      return timestamp;
    }
  }

  Future<void> _viewHistoryItem(dynamic historyItem) async {
    final diagnosisProvider = context.read<DiagnosisProvider>();
    final languageProvider = context.read<LanguageProvider>();
    await diagnosisProvider.openHistoryItem(
      historyItem.problemId,
      historyItem.query,
      languageProvider.isMarathi() ? 'mr' : 'en',
    );

    if (!mounted) return;
    if (diagnosisProvider.currentProblem != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const SolutionScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<LanguageProvider>(
          builder: (context, languageProvider, child) {
            return Text(
              languageProvider.isMarathi() ? 'इतिहास' : 'Search History',
            );
          },
        ),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          Consumer<HistoryProvider>(
            builder: (context, historyProvider, child) {
              if (historyProvider.history.isNotEmpty) {
                return IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _showClearHistoryDialog(context),
                  tooltip: 'Clear History',
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          return Consumer<HistoryProvider>(
            builder: (context, historyProvider, child) {
              if (historyProvider.isLoading) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (historyProvider.history.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 80,
                        color: Colors.grey.shade300,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        languageProvider.isMarathi()
                            ? 'कोणताही इतिहास नाही'
                            : 'No history yet',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        languageProvider.isMarathi()
                            ? 'आपल्या शोधांचा इतिहास येथे दिसेल'
                            : 'Your search history will appear here',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: historyProvider.history.length,
                itemBuilder: (context, index) {
                  final historyItem = historyProvider.history[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.search,
                          color: Colors.green.shade700,
                        ),
                      ),
                      title: Text(
                        historyItem.query,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        _formatTimestamp(historyItem.timestamp),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _viewHistoryItem(historyItem),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  void _showClearHistoryDialog(BuildContext context) {
    final languageProvider = context.read<LanguageProvider>();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          languageProvider.isMarathi() ? 'इतिहास साफ करा?' : 'Clear History?',
        ),
        content: Text(
          languageProvider.isMarathi()
              ? 'आपण खात्रीने सर्व इतिहास हटवू इच्छिता?'
              : 'Are you sure you want to clear all history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(languageProvider.isMarathi() ? 'रद्द करा' : 'Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<HistoryProvider>().clearHistory();
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: Text(languageProvider.isMarathi() ? 'साफ करा' : 'Clear'),
          ),
        ],
      ),
    );
  }
}

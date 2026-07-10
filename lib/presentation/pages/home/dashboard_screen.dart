import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:task_helper/presentation/controllers/task_controller.dart';
import 'package:task_helper/presentation/controllers/theme_controller.dart';
import 'package:task_helper/presentation/controllers/auth_controller.dart';
import '../auth/login_screen.dart';
import 'timer_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskController>(context, listen: false).startListeningToTasks();
    });
  }

  // --- Graphical Analytics Engine Panel ---
  void _showStatsPanel(BuildContext context) {
    final stats = Provider.of<TaskController>(context, listen: false).getProgressStats();

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Velocity Tracker Engine',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: (stats.values.fold<int>(0, (max, e) => e > max ? e : max) + 2).toDouble(),
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          switch (value.toInt()) {
                            case 0: return const Padding(padding: EdgeInsets.only(top: 8.0), child: Text('Daily'));
                            case 1: return const Padding(padding: EdgeInsets.only(top: 8.0), child: Text('Weekly'));
                            case 2: return const Padding(padding: EdgeInsets.only(top: 8.0), child: Text('Monthly'));
                            default: return const Text('');
                          }
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: stats['daily']!.toDouble(), color: const Color(0xFF4F46E5), width: 22, borderRadius: BorderRadius.circular(4))]),
                    BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: stats['weekly']!.toDouble(), color: Colors.cyan, width: 22, borderRadius: BorderRadius.circular(4))]),
                    BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: stats['monthly']!.toDouble(), color: Colors.greenAccent, width: 22, borderRadius: BorderRadius.circular(4))]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --- Dynamic Deadline Modal Picker & Task Injection Sheet ---
  void _showAddTaskSheet(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String selectedEnergy = 'Medium';
    DateTime selectedDateTime = DateTime.now().add(const Duration(hours: 24));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              top: 24, left: 24, right: 24
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Configure Velocity Task', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Task Title', border: OutlineInputBorder())
              ),
              const SizedBox(height: 12),
              TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder())
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedEnergy,
                decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Energy Layer'),
                items: ['High', 'Medium', 'Low'].map((e) => DropdownMenuItem(value: e, child: Text('$e Energy'))).toList(),
                onChanged: (val) => selectedEnergy = val ?? 'Medium',
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text("Deadline Alarm Clock", style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(selectedDateTime.toString().substring(0, 16), style: const TextStyle(color: Color(0xFF4F46E5))),
                trailing: const Icon(Icons.calendar_today, color: Color(0xFF4F46E5)),
                onTap: () async {
                  final DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: selectedDateTime,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (pickedDate != null) {
                    if (!mounted) return;
                    final TimeOfDay? pickedTime = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                    );
                    if (pickedTime != null) {
                      setModalState(() {
                        selectedDateTime = DateTime(
                          pickedDate.year, pickedDate.month, pickedDate.day,
                          pickedTime.hour, pickedTime.minute,
                        );
                      });
                    }
                  }
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                ),
                onPressed: () {
                  if (titleCtrl.text.isNotEmpty) {
                    Provider.of<TaskController>(context, listen: false)
                        .addNewTask(titleCtrl.text, descCtrl.text, selectedEnergy, selectedDateTime);
                    Navigator.pop(context);
                  }
                },
                child: const Text('Inject Automated Task', style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskController = Provider.of<TaskController>(context);
    final themeController = Provider.of<ThemeController>(context);
    final authController = Provider.of<AuthController>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('⚡ TASKiy Engine', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
              icon: const Icon(Icons.bar_chart_rounded),
              onPressed: () => _showStatsPanel(context)
          ),
          IconButton(
            icon: Icon(themeController.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: () => themeController.toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await authController.handleLogout();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF4F46E5),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
        onPressed: () => _showAddTaskSheet(context),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 4.0),
            child: PomodoroTimerWidget(),
          ),
          Expanded(
            child: taskController.tasks.isEmpty
                ? const Center(child: Text('No active tasks in execution layout.', style: TextStyle(color: Colors.grey)))
                : ListView.builder(
              itemCount: taskController.tasks.length,
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final task = taskController.tasks[index];

                return Opacity(
                  opacity: task.isCompleted ? 0.5 : 1.0,
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    color: Theme.of(context).cardColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: IconButton(
                        icon: Icon(
                          task.isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                          color: Colors.green,
                          size: 28,
                        ),
                        onPressed: task.isCompleted
                            ? () {}
                            : () {
                          taskController.completeTask(task.id, task.allocatedXP);
                        },
                      ),
                      title: Text(
                          task.title,
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              decoration: task.isCompleted ? TextDecoration.lineThrough : null
                          )
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(task.description, style: const TextStyle(fontSize: 14)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.access_alarm_rounded, size: 14, color: Colors.orangeAccent),
                              const SizedBox(width: 4),
                              Text(
                                  "Expires: ${task.deadline.toLocal().toString().substring(0, 16)}",
                                  style: const TextStyle(fontSize: 11, color: Colors.orangeAccent, fontWeight: FontWeight.bold)
                              ),
                            ],
                          ),
                        ],
                      ),
                      trailing: Chip(
                        label: Text('${task.allocatedXP} XP', style: const TextStyle(fontWeight: FontWeight.bold)),
                        backgroundColor: task.energyRequired == 'High'
                            ? Colors.redAccent.withOpacity(0.15)
                            : (task.energyRequired == 'Medium'
                            ? Colors.blueAccent.withOpacity(0.15)
                            : Colors.greenAccent.withOpacity(0.15)),
                        side: BorderSide.none,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
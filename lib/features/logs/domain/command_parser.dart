import '../data/models/log_entry.dart';

class CommandResult {
  final String output;
  final bool isError;
  final bool clearTerminal;

  CommandResult(this.output, {this.isError = false, this.clearTerminal = false});
}

class CommandParser {
  final List<LogEntry> logs;

  CommandParser(this.logs);

  CommandResult parse(String input) {
    final parts = input.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts[0].isEmpty) return CommandResult('');

    final command = parts[0].toLowerCase();
    final args = parts.sublist(1);

    switch (command) {
      case 'help':
        return _handleHelp();
      case 'clear':
        return CommandResult('', clearTerminal: true);
      case 'ls':
        return _handleLs();
      case 'cat':
        return _handleCat(args);
      case 'grep':
        return _handleGrep(args);
      case 'kubectl':
        return _handleKubectl(args);
      default:
        return CommandResult('command not found: $command', isError: true);
    }
  }

  CommandResult _handleHelp() {
    return CommandResult('''
AVAILABLE COMMANDS:
  ls                  List available services (log files)
  cat [service]       Display all logs for a specific service
  grep "[pattern]" [s] Search for pattern in service logs
  kubectl get pods    Check status of running microservices
  clear               Clear terminal screen
  help                Display this help message
''');
  }

  CommandResult _handleLs() {
    final services = logs.map((l) => l.service).toSet().toList()..sort();
    if (services.isEmpty) return CommandResult('No services found.');
    return CommandResult(services.map((s) => '$s.log').join('\n'));
  }

  CommandResult _handleCat(List<String> args) {
    if (args.isEmpty) return CommandResult('usage: cat [service]', isError: true);
    
    var serviceName = args[0].replaceAll('.log', '');
    final filteredLogs = logs.where((l) => l.service == serviceName).toList();
    
    if (filteredLogs.isEmpty) return CommandResult('service not found: $serviceName', isError: true);
    
    return CommandResult(filteredLogs.map((l) => '[${l.timestamp.hour}:${l.timestamp.minute}:${l.timestamp.second}] ${l.level}: ${l.message}').join('\n'));
  }

  CommandResult _handleGrep(List<String> args) {
    if (args.length < 2) return CommandResult('usage: grep "[pattern]" [service]', isError: true);
    
    var pattern = args[0].replaceAll('"', '').replaceAll("'", "");
    var serviceName = args[1].replaceAll('.log', '');
    
    final filteredLogs = logs.where((l) => 
      l.service == serviceName && 
      l.message.toLowerCase().contains(pattern.toLowerCase())
    ).toList();
    
    if (filteredLogs.isEmpty) return CommandResult('no matches found for "$pattern" in $serviceName');
    
    return CommandResult(filteredLogs.map((l) => '[${l.timestamp.hour}:${l.timestamp.minute}:${l.timestamp.second}] ${l.level}: ${l.message}').join('\n'));
  }

  CommandResult _handleKubectl(List<String> args) {
    if (args.isEmpty || args[0] != 'get' || (args.length > 1 && args[1] != 'pods')) {
      return CommandResult('only "kubectl get pods" is currently supported in this simulation', isError: true);
    }

    final services = logs.map((l) => l.service).toSet().toList()..sort();
    final List<String> output = ['NAME                STATUS    RESTARTS   AGE'];
    
    for (final service in services) {
      final serviceLogs = logs.where((l) => l.service == service);
      final hasCritical = serviceLogs.any((l) => l.level == 'ERROR');
      
      final status = hasCritical ? 'Running (CrashLoopBackOff)' : 'Running';
      final name = service.padRight(20);
      final age = '2h';
      
      output.add('$name$status   ${hasCritical ? "4" : "0"}          $age');
    }

    return CommandResult(output.join('\n'));
  }
}

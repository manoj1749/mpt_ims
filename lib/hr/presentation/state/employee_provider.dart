import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mpt_ims/hr/data/models/employee.dart';
import 'package:mpt_ims/core/state/base_provider.dart';
import 'package:mpt_ims/hr/repository/employee_repository.dart';
import 'package:mpt_ims/core/utils/company_config.dart';

final employeeBoxProvider = Provider<Box<Employee>>((ref) {
  throw UnimplementedError();
});

final employeeListProvider =
    StateNotifierProvider<EmployeeNotifier, List<Employee>>(
  (ref) => EmployeeNotifier(ref.read(employeeBoxProvider)),
);

class EmployeeNotifier extends BaseProvider<Employee> {
  EmployeeNotifier(Box<Employee> box) : super(EmployeeRepository(box));

  // Map old method names to new base provider methods
  Future<void> loadEmployees() => loadData();
  Future<void> addEmployee(Employee employee) => add(employee);
  Future<void> updateEmployee(Employee employee) => update(employee);
  Future<void> deleteEmployee(Employee employee) => delete(employee);

  // Helper methods
  Employee? getEmployeeByCode(String code) {
    try {
      return state.firstWhere((employee) => employee.employeeCode == code);
    } catch (_) {
      return null;
    }
  }

  Employee? getEmployeeByAadhaar(String aadhaarNumber) {
    try {
      return state
          .firstWhere((employee) => employee.aadhaarNumber == aadhaarNumber);
    } catch (_) {
      return null;
    }
  }

  List<Employee> searchEmployees(String query) {
    final lowercaseQuery = query.toLowerCase();
    return state
        .where((employee) =>
            employee.name.toLowerCase().contains(lowercaseQuery) ||
            employee.employeeCode.toLowerCase().contains(lowercaseQuery) ||
            employee.aadhaarNumber.toLowerCase().contains(lowercaseQuery) ||
            employee.esiNumber.toLowerCase().contains(lowercaseQuery) ||
            employee.pfNumber.toLowerCase().contains(lowercaseQuery))
        .toList();
  }

  double getTotalDailySalary() {
    return state.fold(
        0.0,
        (sum, employee) =>
            sum + (double.tryParse(employee.perDaySalary) ?? 0.0));
  }

  // Generate next sequential employee code
  String generateNextEmployeeCode() {
    final employees = state;
    int maxNumber = 0;

    final prefix = '${companyCodePrefix}EM-';
    final altPrefix = companyCodePrefix == 'MPT' ? 'AIEM-' : 'MPTEM-';

    for (var employee in employees) {
      final code = employee.employeeCode;
      if ((code.startsWith(prefix) || code.startsWith(altPrefix)) &&
          code.contains('-')) {
        final numberPart = code.substring(code.lastIndexOf('-') + 1);
        final number = int.tryParse(numberPart);
        if (number != null && number > maxNumber) {
          maxNumber = number;
        }
      }
    }

    final nextNumber = maxNumber + 1;
    return '$prefix${nextNumber.toString().padLeft(5, '0')}';
  }
}

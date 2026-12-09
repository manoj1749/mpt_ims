import 'package:hive/hive.dart';
import 'package:mpt_ims/core/data/firestore_repository.dart';
import 'package:mpt_ims/hr/data/models/employee.dart';

/// Employee records in Firestore collection 'employees'.
class EmployeeRepository extends FirestoreRepository<Employee> {
  EmployeeRepository(Box<Employee> box) : super(box, 'employees');

  @override
  Map<String, dynamic> toMap(Employee employee) {
    return {
      'name': employee.name,
      'employeeCode': employee.employeeCode,
      'aadhaarNumber': employee.aadhaarNumber,
      'esiNumber': employee.esiNumber,
      'pfNumber': employee.pfNumber,
      'accountNumber': employee.accountNumber,
      'ifscCode': employee.ifscCode,
      'bankName': employee.bankName,
      'branch': employee.branch,
      'perDaySalary': employee.perDaySalary,
      'otSalaryPerHour': employee.otSalaryPerHour,
    };
  }

  @override
  Employee fromMap(Map<String, dynamic> map) {
    return Employee(
      name: map['name'] ?? '',
      employeeCode: map['employeeCode'] ?? '',
      aadhaarNumber: map['aadhaarNumber'] ?? '',
      esiNumber: map['esiNumber'] ?? '',
      pfNumber: map['pfNumber'] ?? '',
      accountNumber: map['accountNumber'] ?? '',
      ifscCode: map['ifscCode'] ?? '',
      bankName: map['bankName'] ?? '',
      branch: map['branch'] ?? '',
      perDaySalary: map['perDaySalary'] ?? '',
      otSalaryPerHour: map['otSalaryPerHour'] ?? '',
    );
  }

  @override
  String idOf(Employee employee) => employee.employeeCode;
}

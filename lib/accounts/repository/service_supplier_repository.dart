import 'package:hive/hive.dart';
import 'package:mpt_ims/accounts/data/models/supplier.dart';
import 'package:mpt_ims/accounts/repository/supplier_repository.dart';

/// Service suppliers: same document format as suppliers, collection 'service_suppliers'.
class ServiceSupplierRepository extends SupplierRepository {
  ServiceSupplierRepository(Box<Supplier> box) : super(box, 'service_suppliers');
}

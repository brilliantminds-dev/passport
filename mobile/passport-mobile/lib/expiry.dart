
const THIRTY_DAYS = 30;
const ZERO = 0;
late ExpiryStatus status;
enum ExpiryStatus {expired, valid, expiring, unknown}


ExpiryStatus classifyExpiry(DateTime? input, { required DateTime now}){
   status = ExpiryStatus.unknown;
   if (input == null) return status;
     status = input.difference(now).inDays  <=  ZERO ?
     ExpiryStatus.expired : input.difference(now).inDays <= THIRTY_DAYS ?
     ExpiryStatus.expiring : ExpiryStatus.valid;
   return status;

}



class DateRanges {
  static (DateTime start, DateTime end) month(DateTime d){
    final s=DateTime(d.year,d.month,1);
    final e=DateTime(d.year,d.month+1,1);
    return (s,e);
  }
}

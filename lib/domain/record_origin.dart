enum RecordOrigin {
  manual('Manual'),
  samsung('Samsung Health');

  const RecordOrigin(this.label);
  final String label;
}

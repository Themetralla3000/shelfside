enum AlbumSort {
  artist('Artist'),
  year('Year'),
  added('Recently added');

  const AlbumSort(this.label);
  final String label;
}

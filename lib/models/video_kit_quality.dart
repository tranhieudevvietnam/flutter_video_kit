enum VideoKitQuality {
  ultra, 
  high,
  medium, 
  low 
}
extension VideoQualityCRF on VideoKitQuality {
  int get crfValue {
    switch (this) {
      case VideoKitQuality.ultra:
        return 18; 
      case VideoKitQuality.high:
        return 20;
      case VideoKitQuality.medium:
        return 23; 
      case VideoKitQuality.low:
        return 28; 
    }
  }
}

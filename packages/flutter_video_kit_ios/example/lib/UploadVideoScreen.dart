import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_video_kit_ios/flutter_video_kit_ios.dart';
import 'package:path_provider/path_provider.dart';

class UploadVideoScreen extends StatefulWidget {
  const UploadVideoScreen({super.key});

  @override
  _UploadVideoScreenState createState() => _UploadVideoScreenState();
}

class _UploadVideoScreenState extends State<UploadVideoScreen> {
  
  File? _processedFile;     // File kết quả sau khi xử lý
  String _status = "Ready"; // Trạng thái hiển thị
  bool _isLoading = false;

  File? fileThumbnail;

  Future<void> _pickAndProcessVideo() async {
    try {
      // 1. Mở File Picker
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        String originalPath = result.files.single.path!;
        
        setState(() {
          _isLoading = true;
          _status = "Analyzing & Converting...";
        });

        // Optional: Check HDR để log cho vui (vì hàm convert bên dưới đã tự lo rồi)
        final isHdr = await FlutterVideoKitIos().checkHDR(input: originalPath);
        print("Video is HDR: $isHdr");

        // 2. Gọi xuống Native Swift để xử lý
        // (Native sẽ tự check HDR -> Tone Map -> Return MP4 Path)
        String? convertedPath = await FlutterVideoKitIos().convertVideoHDR(input: originalPath);

        if (convertedPath != null) {
          setState(() {
            _processedFile = File(convertedPath);
            _status = isHdr ==true 
                ? "✅ Converted HDR to SDR (Safe for Cloud)" 
                : "✅ Video Processed Successfully";
          });
        } else {
          setState(() {
            _status = "❌ Conversion Failed";
          });
        }

        if(File(convertedPath??'').existsSync()){
          // Tạo đường dẫn output cho ảnh thumbnail
          final appDir = await getTemporaryDirectory();
          String thumbOutputPath = "${appDir.path}/thumb_${DateTime.now().millisecondsSinceEpoch}.jpg";
          await FlutterVideoKitIos().getThumbnail(input: convertedPath!, output: thumbOutputPath, width: 500, height: 300);
          fileThumbnail = File(thumbOutputPath);
          if(fileThumbnail?.existsSync()==true){
            setState(() {
            });
          }
        }
      } else {
        // User hủy chọn
        print("User canceled picker");
      }
    } catch (e) {
      setState(() {
        _status = "❌ Error: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Cloud Storage Uploader")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isLoading)
              CircularProgressIndicator()
            else
              ElevatedButton.icon(
                icon: Icon(Icons.video_library),
                label: Text("Pick Video & Convert"),
                onPressed: _pickAndProcessVideo,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                ),
              ),

            SizedBox(height: 20),
            
            Text(
              _status,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),

            SizedBox(height: 20),

            if (_processedFile != null) ...[
              Divider(),
              Text("Ready to Upload:", style: TextStyle(fontWeight: FontWeight.bold)),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(_processedFile!.path, style: TextStyle(fontSize: 12, color: Colors.grey)),
              ),
              Text(
                "Size: ${(_processedFile!.lengthSync() / 1024 / 1024).toStringAsFixed(2)} MB",
                style: TextStyle(color: Colors.green),
              ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  // TODO: Gọi API upload file _processedFile lên server
                  print("Uploading...");
                },
                child: Text("Upload to Cloud"),
              ),

              if(fileThumbnail?.existsSync()==true)...{
                Image.file(fileThumbnail!, width: 100, height: 100,fit: BoxFit.cover,),
              }
            ]
          ],
        ),
      ),
    );
  }
}
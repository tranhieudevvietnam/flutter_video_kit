
import ffmpegkit
import Foundation
import AVFoundation

class VideoHelper {
    
    static func generateThumbnail(from videoPath: String, to imagePath: String, width : Int, height: Int, completion: @escaping (Bool) -> Void) {
        
        // let command = "-ss 00:00:01 -i \"\(videoPath)\" -vframes 1 -q:v 2 \"\(imagePath)\""
        let command = "-ss 00:00:01 -i \"\(videoPath)\" -vf scale=\(width):\(height) -vframes 1 -q:v 2 \"\(imagePath)\""
        print("🚀 Running...: \(command)")
        
        FFmpegKit.executeAsync(command) { session in
            guard let session = session else {
                completion(false)
                return
            }
            
            let returnCode = session.getReturnCode()
            
            if ReturnCode.isSuccess(returnCode) {
                print("✅ Create thumbnail successfully. Output: \(imagePath)")
                completion(true)
            } else {
                print("❌ Failed to create thumbnail. Return code: \(String(describing: returnCode))")
                let logs = session.getLogsAsString()
                print("Log FFmpeg: \(logs ?? "Error")")
                completion(false)
            }
        }
    }
    
    /// Checks if the video file at the given path is HDR (High Dynamic Range).
    /// Uses native AVFoundation for performance (faster than spinning up an FFprobe session).
    public static func isHDR(filePath: String) -> Bool {
        let url = URL(fileURLWithPath: filePath)
        let asset = AVURLAsset(url: url)
        
        // Retrieve the first video track
        guard let track = asset.tracks(withMediaType: .video).first else {
            return false
        }
        
        // Iterate through format descriptions to check color properties
        for format in track.formatDescriptions {
            let formatDesc = format as! CMFormatDescription
            
            // Get format extensions to inspect color characteristics
            if let extensions = CMFormatDescriptionGetExtensions(formatDesc) as? [String: Any] {
                
                // 1. Check Transfer Function (Most critical check)
                if let transferFunc = extensions[kCVImageBufferTransferFunctionKey as String] as? String {
                    // Check for HLG (common on iPhones) or PQ (HDR10/Dolby Vision)
                    if transferFunc == (kCVImageBufferTransferFunction_ITU_R_2100_HLG as String) ||
                        transferFunc == (kCVImageBufferTransferFunction_SMPTE_ST_2084_PQ as String) {
                        print("Detected HDR via Transfer Function: \(transferFunc)")
                        return true
                    }
                }
                
                // 2. Check Color Primaries (Rec.2020/BT.2020)
                if let primaries = extensions[kCVImageBufferColorPrimariesKey as String] as? String {
                    if primaries == (kCVImageBufferColorPrimaries_ITU_R_2020 as String) {
                        print("Detected HDR via Color Primaries: \(primaries)")
                        return true
                    }
                }
            }
        }
        
        return false
    }
    
    /// Converts a video to MP4 (H.264/AAC).
    /// Automatically applies Tone Mapping if the input is HDR to prevent washed-out colors.
    public static func convertVideo(inputPath: String, completion: @escaping (String?, String?) -> Void) {
        
        let url = URL(fileURLWithPath: inputPath)
        let asset = AVURLAsset(url: url)
        
        
        let fileExtension = url.pathExtension.isEmpty ? "mp4" : url.pathExtension
        
        var videoBitrate: Float = 0
        if let track = asset.tracks(withMediaType: .video).first {
            videoBitrate = track.estimatedDataRate
        }
        if videoBitrate == 0 { videoBitrate = 15000000 }
        
        print("Input Extension: .\(fileExtension)")
        print("Original Bitrate: \(videoBitrate / 1000000) Mbps")
        
        let fileName = url.deletingPathExtension().lastPathComponent
        
        let outputFileName = "\(fileName)_converted.\(fileExtension)"
        let outputPath = NSTemporaryDirectory() + outputFileName
        
        if FileManager.default.fileExists(atPath: outputPath) {
            try? FileManager.default.removeItem(atPath: outputPath)
        }
        
        let isVideoHDR = isHDR(filePath: inputPath)
        var command = ""
        
        if isVideoHDR {
            print("Processing HDR Video with Tone Mapping (HDR -> SDR)...")
            
            // Tone Mapping Command (Requires full-gpl FFmpeg build):
            // - zscale=t=linear:npl=100: Transfer to linear light
            // - tonemap=hable: Apply Hable tone mapping algorithm
            // - zscale=t=bt709: Transfer back to BT.709 (SDR) color space
            // - format=yuv420p: Ensure compatibility with all players
            command = "-i \"\(inputPath)\" " +
            "-vf \"zscale=t=linear:npl=100,format=gbrpf32le,zscale=p=bt709,tonemap=tonemap=hable:desat=0,zscale=t=bt709:m=bt709:r=tv,format=yuv420p\" " +
            "-c:v libx264 " +
            "-preset ultrafast " +
            "-c:a copy " +
            "-b:v \(videoBitrate) " +    // Ép bitrate gốc
            "-movflags +faststart " +  // Tối ưu stream
            "\"\(outputPath)\""
            
        } else {
            print("Processing Standard Video (SDR)...")
            
            // Standard Conversion Command
            command = "-i \"\(inputPath)\" " +
            "-c:v libx264 " +
            "-preset ultrafast " +
            "-c:a copy " +
            "-b:v \(videoBitrate) " +    // Ép bitrate gốc
            "-movflags +faststart " +  // Tối ưu stream
            "\"\(outputPath)\""
            
            
        }
        
        // 3. Execute FFmpeg Asynchronously
        FFmpegKit.executeAsync(command) { session in
            guard let session = session else {
                completion(nil, "Session creation failed")
                return
            }
            
            let returnCode = session.getReturnCode()
            
            if ReturnCode.isSuccess(returnCode) {
                print("Convert success: \(outputPath)")
                completion(outputPath, nil)
            } else {
                // Retrieve failure logs if needed:
                // let logs = session.getAllLogsAsString()
                completion(nil, "FFmpeg failed with return code: \(returnCode?.getValue() ?? -1)")
            }
        }
    }
}


import ffmpegkit

class VideoHelper {
    
    // Hàm tạo thumbnail bất chấp định dạng video
    static func generateThumbnail(from videoPath: String, to imagePath: String, width : Int, height: Int, completion: @escaping (Bool) -> Void) {
       
//        let command = "-ss 00:00:01 -i \"\(videoPath)\" -vframes 1 -q:v 2 \"\(imagePath)\""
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
}

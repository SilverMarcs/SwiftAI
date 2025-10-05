////
////  GetCurrentTimeTool.swift
////  SwiftAI
////
////  Created by Zabir Raihan on 05/10/2025.
////
//
//import Foundation
//
//struct GetCurrentTimeTool: Tool {
//    let name = "get_current_time"
//    let description = "Returns the current date and time in a specified timezone."
//    let requiresAIFollowup = true
//    let parameters: [String: Any] = [
//        "type": "object",
//        "properties": [
//            "timezone": [
//                "type": "string",
//                "description": "The timezone identifier (e.g., 'America/New_York', 'Europe/London'). Defaults to 'UTC' if not specified.",
//                "default": "UTC"
//            ]
//        ],
//        "required": []
//    ]
//    
//    func executeTool(arguments: String) -> ToolResult {
//        // Parse arguments
//        let timezone: TimeZone
//        if let data = arguments.data(using: .utf8),
//           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
//           let timezoneStr = json["timezone"] as? String,
//           let tz = TimeZone(identifier: timezoneStr) {
//            timezone = tz
//        } else {
//            timezone = TimeZone(identifier: "UTC") ?? TimeZone.current
//        }
//        
//        // Format current time
//        let formatter = DateFormatter()
//        formatter.timeZone = timezone
//        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss z"
//        
//        let currentTime = formatter.string(from: Date())
//        return ToolResult(text: "Current time: \(currentTime)")
//    }
//}

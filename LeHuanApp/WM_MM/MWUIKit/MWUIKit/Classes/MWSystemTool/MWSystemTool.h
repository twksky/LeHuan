//
//  MWSystemTool.h
//  MWUIKit
//
//  Created by apple on 2022/2/21.
//

#import <Foundation/Foundation.h>

@interface MWSystemTool : NSObject

/// 跳转URL
+ (void)openURL:(NSString *)url completion:(void (^)(BOOL success))completion;

/// 打电话
+ (void)openURLWithPhoneNumber:(NSString *)phone completion:(void (^)(BOOL success))completion;

/// 跳转到应用设置URL
+ (void)openURLToSystemSetting;


@end




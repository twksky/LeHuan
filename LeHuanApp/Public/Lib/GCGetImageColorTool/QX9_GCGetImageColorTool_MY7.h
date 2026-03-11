//
//  GCGetImageColorTool.h
//  Pods
//
//  Created by HuanZheng on 2022/7/9.
//
// 图片自动取色工具

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGetImageColorTool_MY7 : NSObject

//图片自动取色
+ (void)getImageColorWithImage:(UIImage *)image completion:(void(^)(NSString *colorHex))completion;

@end

NS_ASSUME_NONNULL_END

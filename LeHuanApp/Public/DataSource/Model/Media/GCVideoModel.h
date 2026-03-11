//
//  GCVideoModel.h
//  Pods
//
//  Created by HuanZheng on 2022/2/10.
//
// 服务端返回的视频数据模型

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface GCVideoModel : NSObject

//图片地址
@property (nonatomic, copy) NSString *src;
//宽
@property (nonatomic, assign) int32_t width;
//高
@property (nonatomic, assign) int32_t height;
//视频时长
@property (nonatomic, assign) int32_t duration;
//视频封面
@property (nonatomic, copy) NSString *cover;


/// 校验宽高是否合法
- (BOOL)validVideoSize;

@end

NS_ASSUME_NONNULL_END

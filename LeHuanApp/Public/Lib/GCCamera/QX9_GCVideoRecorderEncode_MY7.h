//
//  GCVideoRecorderEncode.h
//  GCPublic
//
//  Created by xqh on 2022/1/27.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <UIKit/UIKit.h>

@interface QX9_GCVideoRecorderEncode_MY7 : NSObject

@property (nonatomic, readonly) NSString *path;

/**
 GCVideoRecorderEncode遍历构造器

 @param path 媒体存发路径
 @param cy   视频分辨率的高
 @param cx   视频分辨率的宽
 @param ch   音频通道
 @param rate 音频的采样比率
 @return     SGRecordEncoder实例
 */
+ (QX9_GCVideoRecorderEncode_MY7*)encoderForPath:(NSString*) path Height:(NSInteger) cy width:(NSInteger) cx channels: (int) ch samples:(Float64) rate;

/**
 初始化方法

 @param path 媒体存发路径
 @param cy   视频分辨率的高
 @param cx   视频分辨率的宽
 @param ch   音频通道
 @param rate 音频的采样率
 @return     SGRecordEncoder实例
 */
- (instancetype)initPath:(NSString*)path Height:(NSInteger)cy width:(NSInteger)cx channels: (int)ch samples:(Float64)rate;

/**
  完成视频录制时调用

 @param handler 完成的回调block
 */
- (void)finishWithCompletionHandler:(void (^)(void))handler;

/**
 *  通过这个方法写入数据
 *
 *  @param sampleBuffer 写入的数据
 *  @param isVideo      是否写入的是视频
 *
 *  @return 写入是否成功
 */

/**
 写入数据

 @param sampleBuffer  写入的数据
 @param isVideo       是否写入的是视频
 @return              是否写入成功
 */
- (BOOL)encodeFrame:(CMSampleBufferRef)sampleBuffer isVideo:(BOOL)isVideo;

@end


//
//  GCIMForwardMsgModel.h
//  Pods
//
//  Created by HuanZheng on 2022/2/23.
//

#import <Foundation/Foundation.h>
#import <GCPublic/GCPhotoModel.h>
#import <GCPublic/GCVideoModel.h>

/// 发送消息类型
typedef NS_ENUM(NSUInteger, GCIMForwardContentType) {
    GCIMForwardContentTypeText,  //文本
    GCIMForwardContentTypePhoto, //图片
    GCIMForwardContentTypeVideo, //视频
};


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCIMForwardMsgModel_MY7 : NSObject
//类型
@property (nonatomic, assign) GCIMForwardContentType contentType;
//文字
@property (nonatomic, copy, nullable) NSString *text;
//图片
@property (nonatomic, strong, nullable) GCPhotoModel *photo;
//视频
@property (nonatomic, strong, nullable) GCVideoModel *video;

@end

NS_ASSUME_NONNULL_END

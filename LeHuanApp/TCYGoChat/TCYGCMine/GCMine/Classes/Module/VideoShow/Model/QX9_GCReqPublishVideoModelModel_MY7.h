//
//  QX9_GCReqPublishVideoModelModel_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/5/30.
//

#import <Foundation/Foundation.h>

///视频秀审核状态
typedef NS_ENUM(NSInteger,GCVideoShowStatus)
{
    GCVideoShowStatus_Approved = 1,     /// 正常
    GCVideoShowStatus_Review = 2, ///<审核中
    GCVideoShowStatus_Reject = 3, ///<审核不通过
};

@class QX9_GCVideoShowModel_MY7;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCReqPublishVideoModelModel_MY7 : NSObject

@property (nonatomic, strong)UIImage *coverImage; // 视频封面图片
@property (nonatomic, strong)UIImage *customCoverImage; // 自定义封面图片



@property (nonatomic, strong)QX9_GCVideoShowModel_MY7 *videoInfo;

@end


@interface QX9_GCVideoShowModel_MY7 : NSObject

// 审核的链接
@property (nonatomic, copy)NSString *videoUrl;

// 视频封面
@property (nonatomic, copy)NSString *videoPic;

// 审核状态
@property (nonatomic, assign)GCVideoShowStatus status;

// 视频范例
@property (nonatomic, copy)NSString* videoCase;
//图片范例

@property (nonatomic, copy)NSString* photoCase;

// 展示效果范例
@property (nonatomic, copy)NSString* effectCase;

@end
NS_ASSUME_NONNULL_END

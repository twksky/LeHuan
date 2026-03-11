//
//  GCShareItem.h
//  GCPublic
//
//  Created by Yufei on 2022/3/1.
//
// 分享数据

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

//分享内容类型
typedef NS_ENUM(NSInteger,GCShareContentType)
{
    GCShareContentTypeNone,
    GCShareContentTypeMoment, //动态
    GCShareContentTypeFamily, //家族
    GCShareContentTypeUser, //用户
    GCShareContentTypeApp, //应用
};

@interface QX9_GCShareItem_MY7 : NSObject

/// 标题
@property (nonatomic, copy) NSString * title;

/// 描述
@property (nonatomic, copy) NSString * des;

/// 图片地址
@property (nonatomic, copy) NSString * iconUrl;

/// 内容地址
@property (nonatomic, copy) NSString * contentUrl;

/// 内容id
@property (nonatomic, assign) int64_t contentId;

/// 分享类型
@property (nonatomic, assign) GCShareContentType shareType;


@end

NS_ASSUME_NONNULL_END

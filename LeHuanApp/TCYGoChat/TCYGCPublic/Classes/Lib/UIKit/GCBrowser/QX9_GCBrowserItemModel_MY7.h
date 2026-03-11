//
//  GCBrowserItemModel.h
//  AFBrowser
//
//  Created by Yufei on 2022/1/24.
//
//  图片模型

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger,GCBrowserType)
{
    GCBrowserTypePhoto, //图片
    GCBrowserTypeVideo, //视频
};

@interface QX9_GCBrowserItemModel_MY7 : NSObject

//图片
/// 图片地址
@property (nonatomic, copy) NSString * imgUrl;
/// 默认图片
@property (nonatomic, copy, readonly) UIImage * defaultImg;

/// 数据类型
@property (nonatomic, assign) GCBrowserType type;

//视频
@property (nonatomic, copy) NSString * src; //地址
@property (nonatomic, copy) NSString * coverUrl; //封面
@property (nonatomic, assign) CGFloat duration; //时长
@property (nonatomic, assign) CGFloat width; //宽
@property (nonatomic, assign) CGFloat height; //高

@end

NS_ASSUME_NONNULL_END

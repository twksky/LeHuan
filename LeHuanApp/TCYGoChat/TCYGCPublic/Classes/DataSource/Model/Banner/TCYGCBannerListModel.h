//
//  GCBannerListModel.h
//  AFBrowser
//
//  Created by Yufei on 2022/3/3.
//
// banner列表

#import <Foundation/Foundation.h>
@class GCBannerItem;
NS_ASSUME_NONNULL_BEGIN

@interface TCYGCBannerListModel : NSObject

@property (nonatomic, strong) NSArray <GCBannerItem *> * banners;

@end


@interface GCBannerItem : NSObject

@property (nonatomic, assign) int64_t bannerId; //id
@property (nonatomic, copy) NSString * pic; //图片地址
@property (nonatomic, assign) int64_t rank;
@property (nonatomic, copy) NSString * jumpUrl; //跳转地址
@property (nonatomic, assign) int32_t jumpType; //1:原生 2:h5


@end
NS_ASSUME_NONNULL_END

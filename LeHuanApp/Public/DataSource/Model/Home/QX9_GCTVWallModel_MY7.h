//
//  QX9_GCTVWallModel_MY7.h
//  GCPublic
//
//  Created by Apple on 2024/2/26.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class QX9_GCTVWallItem_MY7;

@interface QX9_GCTVWallModel_MY7 : NSObject


@property (nonatomic ,strong)NSArray<QX9_GCTVWallItem_MY7*> *list;

@end



@interface QX9_GCTVWallItem_MY7 : NSObject

@property (nonatomic, strong)NSString *createTime;
@property (nonatomic, strong)NSString *originName;
@property (nonatomic, strong)NSString *productName;
@property (nonatomic, assign)int32_t productNum;
@property (nonatomic, strong)NSString * productPic;
@property (nonatomic, strong)NSString *targetName;

// 0 礼物    1，充值
@property (nonatomic ,assign)int32_t type;


@end

NS_ASSUME_NONNULL_END

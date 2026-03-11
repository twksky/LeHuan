//
//  GCUserRoamModel.h
//  GCPublic
//
//  Created by Apple on 2023/4/25.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface GCUserRoamModel : NSObject

//// 总共更新的次数
@property (nonatomic, assign)int32_t sumCount;
//// 今日更新的次数
@property (nonatomic, assign)int32_t dayCount;
//更新所需费用，非空时需要扣费
@property (nonatomic, assign)int32_t amount;
// 经度
@property (nonatomic, assign)double longitude;
//// 纬度
@property (nonatomic, assign)double latitude;

@property (nonatomic, copy)NSString* province;

@property (nonatomic, copy)NSString* city;

//是否选择过慢游信息
- (BOOL)hasRoamInfo;

@end

NS_ASSUME_NONNULL_END

//
//  QX9_GCOneKeyAccostModel_MY7.h
//  GCPublic
//
//  Created by Apple on 2023/7/12.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN



@class QX9_GCOneKeyAccostUserModel_MY7;

@interface QX9_GCOneKeyAccostModel_MY7 : NSObject

// 是否有效
@property (nonatomic, assign)BOOL once;

// 免费搭讪次数
@property (nonatomic, assign)int32_t leaveTimes;

@property (nonatomic, strong) NSArray<QX9_GCOneKeyAccostUserModel_MY7 *> *user;


@end


@interface QX9_GCOneKeyAccostUserModel_MY7 : NSObject

@property (nonatomic, strong)NSString *icon;

@property (nonatomic, assign)int64_t userId;

// 昵称
@property (nonatomic ,strong)NSString *name;

// 是否选中
@property (nonatomic, assign)BOOL checked;

@end


@interface QX9_GCOneKeyCountDown_MY7 : NSObject

// 视频剩余时间
@property (nonatomic, assign)int64_t countDownTime;
/// 通话时长展示
- (NSString *)displayTime:(NSInteger)leftTime;
@end

NS_ASSUME_NONNULL_END

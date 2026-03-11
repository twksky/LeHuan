//
//  GCHotChatGfitViewModel.h
//  Pods
//
//  Created by HuanZheng on 2022/4/14.
//
// 热聊合成能量礼物Model

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHotChatGiftViewModel_MY7 : NSObject
//排序值
@property (nonatomic, assign) int32_t rank;
//礼物id
@property (nonatomic, assign) int64_t giftId;
//礼物图标
@property (nonatomic, copy) NSString *giftIconUrl;
//金币数
@property (nonatomic, copy) NSString *coinNumStr;
//是否激活
@property (nonatomic, assign) BOOL isActivated;
//是否执行动画成功
@property (nonatomic, assign) BOOL firstAnimationComplete;
//显示文本
@property (nonatomic, copy, readonly) NSString *showText;
//点击回调
@property (nonatomic, copy) void(^didClickHandler)(QX9_GCHotChatGiftViewModel_MY7 *model);

@end

@interface GCShiwuGiftModel : QX9_GCHotChatGiftViewModel_MY7
//int64 id = 1;
//  int64 giftId = 2;
//  string giftName = 3;
//string giftUrl = 11; // 礼物图片
//string giftPrice = 12; // 价值
//  int64 num = 4;
//  string nickname = 5;
//  string avatar = 6;
//  string greeting = 7;
//  int64 status = 8; // 状态 2:已领取 3:兑换中 4:已兑换
//  string PhotoBack = 9;
//  int64 photoStatus = 10;// 图片审核状态 1:待审核 2:已通过 3:已拒绝
/// id
@property (nonatomic, assign) int64_t rId;
@property (nonatomic, copy) NSString *giftName;
@property (nonatomic, copy) NSString *giftUrl;
@property (nonatomic, copy) NSString *giftPrice;
@property (nonatomic, assign) int64_t num;

@property (nonatomic, copy) NSString *nickname;
@property (nonatomic, copy) NSString *avatar;
@property (nonatomic, copy) NSString *greeting;
@property (nonatomic, assign) int64_t status;

@property (nonatomic, copy) NSString *photoBack;
@property (nonatomic, assign) int64_t photoStatus;

@property (nonatomic, assign) int64_t targetId;

@property (nonatomic, copy) NSString *point;

@property (nonatomic, assign) int64_t kind;//1
@property (nonatomic, copy) NSString *remark;

@end

NS_ASSUME_NONNULL_END

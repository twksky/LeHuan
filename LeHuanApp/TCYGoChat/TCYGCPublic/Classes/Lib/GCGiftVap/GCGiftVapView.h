//
//  GCGiftVapView.h
//  GCPublic
//
//  Created by xqh on 2022/2/23.
//

#import <UIKit/UIKit.h>


///优先级
typedef NS_ENUM(NSUInteger, GCGiftDisplayPriority) {
    GCGiftDisplayPriorityLow,     ///< 低优先级
    GCGiftDisplayPriorityNormal,  ///< 中优先级 - B 送给自己的礼物
    GCGiftDisplayPriorityHigh,    ///< 高优先级 - A 自己送出的礼物
    GCGiftDisplayPriorityAirdrop, ///< 空投先级 -
    GCGiftDisplayPriorityMatchMarking, ///< 相亲动画先级 -

};

///动画播放状态
typedef NS_ENUM(NSUInteger, GCGiftDisplayPlayStatus) {
    GCGiftDisplayPlayStatus_None,
    GCGiftDisplayPlayStatus_Playing,
    GCGiftDisplayPlayStatus_Finish,
};

///播放类型
typedef NS_ENUM(NSUInteger, GCVapPlayType) {
    GCVapPlayType_Gift,///<播放礼物动画
    GCVapPlayType_Airdrop,///播放空投动画
    GCVapPlayType_MatchMarking,///播放相亲动画
};


@class GCGiftModel;
@interface GCGiftVapView : UIView

///添加礼物动画播放
- (void)addGiftModel:(GCGiftModel *)gift priority:(GCGiftDisplayPriority)priority;

///添加空投动画播放
- (void)addAirDrop;

///播放相亲动效
- (void)addMatchMarkingAnimation:(NSString *)url;

@end



#pragma mark -


@interface QX9_GCGiftVapModel_MY7 : NSObject

@property (nonatomic, strong) GCGiftModel *gift;

///播放类型 礼物/空投
@property (nonatomic, assign) GCVapPlayType playType;

///动画地址（网络地址）
@property (nonatomic, copy) NSString *animationUrl;

///优先级
@property (nonatomic, assign) GCGiftDisplayPriority priority;
///播放状态
@property (nonatomic, assign) GCGiftDisplayPlayStatus playStatus;
///加入时间
@property (nonatomic, assign) int64_t timestamp;


+ (instancetype)modelWithGift:(GCGiftModel *)gift priority:(GCGiftDisplayPriority)priority timestamp:(int64_t)timestamp;

@end


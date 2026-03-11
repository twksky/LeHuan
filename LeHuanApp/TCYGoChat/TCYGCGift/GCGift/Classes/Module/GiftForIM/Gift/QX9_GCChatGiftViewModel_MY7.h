//
//  GCChatGiftViewModel.h
//  GCGift
//
//  Created by xqh on 2022/4/2.
//

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCGiftModel.h>



// 从哪个界面送礼物
typedef NS_ENUM(NSUInteger, GCChatGiftViewFromType) {
    GCChatGiftViewFromType_Chat,///<聊天界面
    GCChatGiftViewFromType_VideoChat,///<视频聊天
};

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatGiftViewModel_MY7 : NSObject

///金币
@property (nonatomic, assign) int64_t goldCoin;

///接收者ID
@property (nonatomic, assign) int64_t reciverId;
///群聊为选中的member 、 聊天室为GCGiftMicUser
@property (nonatomic, strong) NSMutableArray *selectMembers;

@property (nonatomic, strong) NSArray *allMembers;
///receiver id 是否在member里
@property (nonatomic, assign) BOOL reciverInMember;
///会话ID
@property (nonatomic, assign) int64_t conversationId;
@property (nonatomic, assign) GCConversationType conversationType;

@property (nonatomic, assign) GCChatGiftViewFromType fromType;

@property (nonatomic, assign) int64_t roomId;
///房间类型
@property (nonatomic, assign) GCRoomMode roomModel;

@property (nonatomic, assign) int64_t tabIndex;

///实物礼物男性数组
@property (nonatomic, strong,readonly) NSArray *shitiGiftMaleArray;
///实物礼物女性数组
@property (nonatomic, strong,readonly) NSArray *shitiGiftFemaleArray;
///当前选择的性别tab (1=男, 11=女)
@property (nonatomic, assign) int64_t selectedGenderTab;

///当前栏目数据
@property (nonatomic, strong,readonly) NSArray *giftArray;
@property (nonatomic, assign,readonly) BOOL needRefreshCloumn;
@property (nonatomic, assign,readonly) GCGiftBagType nowBagType;

@property (nonatomic, strong) GCGiftSendReqModel *reqModel;

///页面初始数据
- (void)loadDefaultData;
///更新金币
- (void)updateGold;

///加载栏目数据、是否需要清除缓存
- (void)loadGiftDataWithType:(GCChatGiftViewCloumnType)type isRefresh:(BOOL)refresh;

- (NSArray *)defaultSelectMembers;

///根据选择的性别tab更新显示的礼物数组
- (void)updateShitiGiftArrayByGender;

- (void)requestSendGift:(GCGiftModel *)giftModel count:(int32_t)count complete:(void (^)(BOOL isSuccess))complete;

// 判断是否有gift
- (void)hasGiftBagscomplete:(void(^)(BOOL hasBags))complete;
@end

NS_ASSUME_NONNULL_END

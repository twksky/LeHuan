//
//  GCChatGiftViewModel.m
//  GCGift
//
//  Created by xqh on 2022/4/2.
//

#import "QX9_GCChatGiftViewModel_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCDataBase.h>
#import <GCPublic/GCCommonDatabase.h>
#import <GCPublic/GCWallet.h>
#import <GCPublic/GCFamilyDetailModel.h>

@interface QX9_GCChatGiftViewModel_MY7 ()

///正常礼物
@property (nonatomic, strong) NSArray *nomalGiftArray;
///实物礼物男性数组
@property (nonatomic, strong) NSArray *shitiGiftMaleArray;
///实物礼物女性数组
@property (nonatomic, strong) NSArray *shitiGiftFemaleArray;
///贵族礼物数组
@property (nonatomic, strong) NSArray *nobGiftArray;

@property (assign, nonatomic) BOOL needRefreshCloumn;

@property (nonatomic, assign) GCGiftBagType nowBagType;
@end

@implementation QX9_GCChatGiftViewModel_MY7

- (instancetype)init
{
    self = [super init];
    if (self) {
        self.reqModel = [GCGiftSendReqModel new];
        self.selectedGenderTab = 1; // 默认选择男性
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(updateGold) name:GCNotification_RechargeSuccess object:nil];
    }
    return self;
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)loadDefaultData {
    if (self.tabIndex == 0) {
        [self loadGiftDataWithType:GCChatGiftViewCloumnType_Normal isRefresh:YES];
    }
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        [self updateGold];
    });
}

- (void)updateGold {
    WeakSelf(self);
    [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            GCWallet * wallet = (GCWallet *)response.data;
            dispatch_async(dispatch_get_main_queue(), ^{
                weakself.goldCoin = wallet.coin;
            });
        }
    }] getWalletBalance];
}

- (void)loadGiftDataWithType:(GCChatGiftViewCloumnType)type isRefresh:(BOOL)refresh {
    switch (type) {
        case GCChatGiftViewCloumnType_Normal: {
            if (refresh) self.nomalGiftArray = nil;
            [self showGiftNomal];
        }
            break;
        case GCChatGiftViewCloumnType_Shiti: {
            if (refresh) {
                self.shitiGiftMaleArray = nil;
                self.shitiGiftFemaleArray = nil;
            }
            [self showGiftShiti];
        }
            break;
        case GCChatGiftViewCloumnType_Noble:
            if (refresh) self.nobGiftArray = nil;
            [self showGiftNobility];
            break;
        case GCChatGiftViewCloumnType_Bag:
            [self showGiftMyBag];
            break;
        default:
            break;
    }
}
      
- (void)reloadDataWithBagType:(GCGiftBagType)bagType {
    switch (bagType) {
        case GCGiftBagTypeMyBag:
            [self loadGiftDataWithType:GCChatGiftViewCloumnType_Bag isRefresh:YES];
            break;
        case GCGiftBagTypeFamily:
        case GCGiftBagTypeChat:
            [self loadGiftDataWithType:GCChatGiftViewCloumnType_Normal isRefresh:YES];
            break;
        case GCGiftBagTypeNobleGroup:
        case GCGiftBagTypeNobleSingle:
            [self loadGiftDataWithType:GCChatGiftViewCloumnType_Noble isRefresh:YES];
            break;
        case GCGiftBagTypeShiti:
            [self loadGiftDataWithType:GCChatGiftViewCloumnType_Shiti isRefresh:YES];
            break;
        default:
            break;
    }
}
      
///点击礼物
- (void)showGiftNomal {
    
    GCGiftBagType bagT = GCGiftBagTypeChat;
    if (self.conversationType == GCConversationTypeGroupChat || self.conversationType == GCConversationTypeAudioRoom || self.conversationType == GCConversationTypePlayAudioRoom) {
        bagT = GCGiftBagTypeFamily;
    }

    if (self.nomalGiftArray.count) {
        _giftArray = self.nomalGiftArray.copy;
        self.nowBagType = bagT;
        self.needRefreshCloumn = YES;
        return;
    }
    
    WeakSelf(self);
    [self getGiftNewRank:bagT complete:^(NSArray *giftArray) {
        weakself.nowBagType = bagT;
        weakself.nomalGiftArray = giftArray.copy;
        self->_giftArray = weakself.nomalGiftArray.copy;
        weakself.needRefreshCloumn = YES;
    }];

}

///点击实物礼物
- (void)showGiftShiti {
    
    // 如果已经有数据，根据当前选择的性别tab显示对应的数组
    if (self.shitiGiftMaleArray.count > 0 || self.shitiGiftFemaleArray.count > 0) {
        self.nowBagType = GCGiftBagTypeShiti;
        [self updateShitiGiftArrayByGender];
        self.needRefreshCloumn = YES;
        return;
    }
    
    WeakSelf(self);
    [self getShitiGiftNewRank:GCGiftBagTypeShiti complete:^(NSArray *giftArray) {
        weakself.nowBagType = GCGiftBagTypeShiti;
        // 数据已经在getShitiGiftNewRank中分类并保存到shitiGiftMaleArray和shitiGiftFemaleArray
        // 根据性别tab显示对应的数组
        [weakself updateShitiGiftArrayByGender];
        weakself.needRefreshCloumn = YES;
    }];

}

///根据选择的性别tab更新显示的礼物数组
- (void)updateShitiGiftArrayByGender {
    if (self.selectedGenderTab == 1) {
        // 男性
        self->_giftArray = self.shitiGiftMaleArray ? self.shitiGiftMaleArray.copy : @[];
    } else if (self.selectedGenderTab == 11) {
        // 女性
        self->_giftArray = self.shitiGiftFemaleArray ? self.shitiGiftFemaleArray.copy : @[];
    } else {
        // 默认显示男性
        self->_giftArray = self.shitiGiftMaleArray ? self.shitiGiftMaleArray.copy : @[];
    }
    // 触发刷新
    self.needRefreshCloumn = YES;
}

///点击贵族礼物
- (void)showGiftNobility {
    GCGiftBagType bagT = GCGiftBagTypeNobleSingle;
    if (self.conversationType == GCConversationTypeGroupChat || self.conversationType == GCConversationTypeAudioRoom || self.conversationType == GCConversationTypePlayAudioRoom) {
        bagT = GCGiftBagTypeNobleGroup;
    }

    if (self.nobGiftArray.count) {
        _giftArray = self.nobGiftArray.copy;
        self.nowBagType = bagT;
        self.needRefreshCloumn = YES;
        return;
    }
    
    WeakSelf(self);
    [self getGiftNewRank:bagT complete:^(NSArray *giftArray) {
        weakself.nowBagType = bagT;
        weakself.nobGiftArray = giftArray.copy;
        self->_giftArray = weakself.nobGiftArray.copy;
        weakself.needRefreshCloumn = YES;
    }];
}

- (void)showGiftMyBag {
    WeakSelf(self);
    [self getGiftNewRank:GCGiftBagTypeMyBag complete:^(NSArray *giftArray) {
        weakself.nowBagType = GCGiftBagTypeMyBag;
        self->_giftArray = giftArray.copy;
        weakself.needRefreshCloumn = YES;
    }];
}


- (void)hasGiftBagscomplete:(void(^)(BOOL hasBags))complete
{
    WeakSelf(self);
    [self getGiftNewRank:GCGiftBagTypeMyBag complete:^(NSArray *giftArray) {
        
        !complete ?: complete(giftArray.count>0);
        
    }];
}

- (void)getGiftNewRank:(GCGiftBagType)bagType complete:(void(^)(NSArray *giftArray))complete {

   [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        GCLog(@"response = %@",response.data);
       
       id gift = [response.data valueForKey:@"gift"];
        NSArray *respArray = [NSArray yy_modelArrayWithClass:GCGiftModel.class json:gift];
       NSMutableArray *giftIds = [NSMutableArray new];
       for (GCGiftModel *gift in respArray) {
           [giftIds addObject:@(gift.gId)];
       }
       NSMutableArray *giftArray = [GCCommonDatabase getGiftListWithGIds:giftIds.copy].mutableCopy;

       for (GCGiftModel *giftRes in respArray) {
           for (GCGiftModel *gift2 in giftArray.reverseObjectEnumerator) {
               if (bagType != GCGiftBagTypeMyBag && gift2.status != GCGiftStatusNormal) {
                   [giftArray removeObject:gift2];///下架的礼物，不在列表展示
                   continue;
               }
               if (giftRes.gId == gift2.gId) {
                   gift2.rank = giftRes.rank;
                   gift2.bagType = bagType;
                   if (bagType == GCGiftBagTypeMyBag) {
                       gift2.bagNum = giftRes.bagNum;
                   }
                   break;
               }
           }
       }
       
       NSSortDescriptor *rank = [NSSortDescriptor sortDescriptorWithKey:@"rank" ascending:YES];
       NSSortDescriptor *rank2 = [NSSortDescriptor sortDescriptorWithKey:@"updateTime" ascending:NO];

       //数据重新按照rank字段的值进行升序排列
       NSArray *sortArray = [[giftArray sortedArrayUsingDescriptors:@[rank,rank2]] mutableCopy];
       if (complete) {
           complete(sortArray);
       }
   }] getGiftListWithType:bagType];
}

- (void)getShitiGiftNewRank:(GCGiftBagType)bagType complete:(void(^)(NSArray *giftArray))complete {

   [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        GCLog(@"response = %@",response.data);
       
       id gift = [response.data valueForKey:@"gift"];
        NSArray *respArray = [NSArray yy_modelArrayWithClass:GCGiftModel.class json:gift];
       NSMutableArray *giftIds = [NSMutableArray new];
       for (GCGiftModel *gift in respArray) {
           [giftIds addObject:@(gift.gId)];
       }
       NSMutableArray *giftArray = [GCCommonDatabase getGiftListWithGIds:giftIds.copy].mutableCopy;

       for (GCGiftModel *giftRes in respArray) {
           for (GCGiftModel *gift2 in giftArray.reverseObjectEnumerator) {
               if (bagType != GCGiftBagTypeMyBag && gift2.status != GCGiftStatusNormal) {
                   [giftArray removeObject:gift2];///下架的礼物，不在列表展示
                   continue;
               }
               if (giftRes.gId == gift2.gId) {
                   gift2.rank = giftRes.rank;
                   gift2.bagType = bagType;
                   gift2.gender = giftRes.gender; // 更新gender属性，用于后续分类
                   if (bagType == GCGiftBagTypeMyBag) {
                       gift2.bagNum = giftRes.bagNum;
                   }
                   break;
               }
           }
       }
       
       NSSortDescriptor *rank = [NSSortDescriptor sortDescriptorWithKey:@"rank" ascending:YES];
       NSSortDescriptor *rank2 = [NSSortDescriptor sortDescriptorWithKey:@"updateTime" ascending:NO];

       //会分成两个array
       //男的array和女的array。
       //如果GCGiftModel里面gender = 1则放在男的array，如果gender = 11则放在女的array
       NSMutableArray *maleArray = [NSMutableArray new];
       NSMutableArray *femaleArray = [NSMutableArray new];
       
       for (GCGiftModel *gift in giftArray) {
           if (gift.gender == 1) {
               // 男性礼物
               [maleArray addObject:gift];
           } else if (gift.gender == 11) {
               // 女性礼物
               [femaleArray addObject:gift];
           }
       }
       
       GCLog(@"实物礼物分类 - 总数:%lu, 男性:%lu, 女性:%lu", (unsigned long)giftArray.count, (unsigned long)maleArray.count, (unsigned long)femaleArray.count);
       
       //数据重新按照rank字段的值进行升序排列
       NSArray *sortMaleArray = [maleArray sortedArrayUsingDescriptors:@[rank,rank2]];
       NSArray *sortFemaleArray = [femaleArray sortedArrayUsingDescriptors:@[rank,rank2]];
       
       // 保存到属性中
       self.shitiGiftMaleArray = sortMaleArray;
       self.shitiGiftFemaleArray = sortFemaleArray;
       
       // 根据当前选择的性别tab返回对应的数组
       NSArray *sortArray = self.selectedGenderTab == 1 ? sortMaleArray : sortFemaleArray;
       GCLog(@"当前选择的性别tab:%lld, 返回数组数量:%lu", self.selectedGenderTab, (unsigned long)sortArray.count);
       if (complete) {
           complete(sortArray);
       }
   }] getGiftListWithType:bagType];
}


- (NSArray *)defaultSelectMembers {
    if (self.conversationType == GCConversationTypeGroupChat) {
        
        if (self.reciverId > 0 && self.conversationId != self.reciverId) {
            for (GCFamilyMemberModel *model in self.allMembers) {
                if (model.info.userId == self.reciverId) {
                    self.reciverInMember = YES;
                    [self.selectMembers addObject:model];
                    break;
                }
            }
            if (!self.reciverInMember) {
                GCFamilyMemberModel *model = [GCFamilyMemberModel new];
                GCUserModel *reciver = [GCDatabase getUserWithId:self.reciverId];
                if (!reciver) {
                    reciver = [GCUserModel new];
                    reciver.userId = self.reciverId;
                }
                model.info = reciver;
                [self.selectMembers addObject:model];
            }
        }
    }
    return self.selectMembers;
}

- (void)loadAllMembers {
//    if (self.conversationType == GCConversationTypeGroupChat) {
//        WeakSelf(self);
//        [[[self.api makeDataClass:GCMemberListModel.class] makeSuccessHandler:^(MWResponseModel *response) {
//            GCMemberListModel *listModel = (GCMemberListModel *)response.data;
//            weakself.chatVm.conversation.family.members = listModel.members;
//        }] getFamilyMembersWithPos:0 size:self.chatVm.conversation.family.memberNum familyId:self.chatVm.conversation.conversationId rankType:GCFamilyMemberRankTypeNone];
//    }
}

#pragma mark - send gift
- (void)requestSendGift:(GCGiftModel *)giftModel count:(int32_t)count complete:(void (^)(BOOL isSuccess))complete {
    
    if (self.conversationId == MWCache.user.family.familyId &&  MWCache.user.family.muteStatus == GCFamilyMemberMuteTypeMute && MWCache.user.family.rmMuteTime > ServerTimestamp) {
        MWToast.showMsg(@"你已被禁言，暂不可送礼");
        if (complete) {
            complete(NO);
        }
        return;
    }

    if (!giftModel) {
        MWToast.showMsg(@"请先选择礼物哦~");
        if (complete) {
            complete(NO);
        }
        return;
    }
    
    NSMutableArray *ids = [NSMutableArray new];
    if (self.conversationType == GCConversationTypeChat) {
        int64_t reciveId = self.reciverId ?: self.conversationId;
        [ids addObject:@(reciveId)];
    } else if (self.conversationType == GCConversationTypeGroupChat) {
        for (GCFamilyMemberModel *member in self.selectMembers) {
            [ids addObject:@(member.info.userId)];
        }
    } else if (self.conversationType == GCConversationTypeAudioRoom ||
               self.conversationType == GCConversationTypePlayAudioRoom) {
        for (GCGiftMicUser *member in self.selectMembers) {
            [ids addObject:@(member.userId)];
        }
    }

    if (!ids.count) {
        MWToast.showMsg(@"请先选择送礼对象！");
        if (complete) {
            complete(NO);
        }
        return;
    }
    
    self.reqModel = [GCGiftSendReqModel modelWithGift:giftModel count:count conversationId:self.conversationId conversationType:self.conversationType userIds:ids];
    self.reqModel.roomId = self.roomId;
    self.reqModel.bagType = giftModel.bagType;
    self.reqModel.roomModel = self.roomModel;
    if (self.conversationType == GCConversationTypeAudioRoom ||
        self.conversationType == GCConversationTypePlayAudioRoom) {
        self.reqModel.micUsers = self.selectMembers;
    }
    if (self.conversationType == GCConversationTypeGroupChat) {
        NSMutableArray *micUsers = [NSMutableArray new];
        for (GCFamilyMemberModel *model in self.selectMembers) {
            [micUsers addObject:[GCGiftMicUser modelWithUser:model.info]];
        }
        self.reqModel.micUsers = micUsers.copy;
    }
    
//    MWToast *toast = MWToast.showHud();
    WeakSelf(self);
    [[[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
//        [toast hide];
        if (complete) {
            complete(YES);
        }
    }] makeFailureHandler:^(MWResponseModel *response) {
//        [toast hide];
        if (complete) {
            complete(NO);
        }

        switch (response.code) {
            case GCResponseCodeFailedGiftPriceChange:
            case GCResponseCodeFailedGiftSoldout:
            {
                MWToast.showMsg(response.msg);
                [weakself reloadDataWithBagType:weakself.reqModel.bagType];
            }
                break;

            default:
                break;
        }
    }] sendGiftWithReqModel:self.reqModel];
}

#pragma mark - lazy

- (NSMutableArray *)selectMembers {
    if (!_selectMembers) {
        _selectMembers = [NSMutableArray new];
    }
    return _selectMembers;
}




@end

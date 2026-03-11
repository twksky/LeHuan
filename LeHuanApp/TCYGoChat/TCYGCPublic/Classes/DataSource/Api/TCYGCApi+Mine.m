//
//  GCApi+Mine.m
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//

#import "GCApi+Mine.h"
#import "GCApi+IM.h"
#import "GCApi+Message.h"
#import "MWCache+MemoryAndDisk.h"
#import "MWCache+Disk.h"
#import "GCUserDetailModel.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCWallet.h>
#import "GCRtcModuleService.h"
#import "GCApi+Public.h"
#import "MWDataSync+Extension.h"
#import "GCDataBase.h"
#import "GCSettingModel.h"
#import "GCBeautyModel.h"

#import <GCPublic/GCUserInfoModel.h>
#import "UIImage+Luban_iOS_Extension_h.h"
#import <GCPublic/QX9_GCDevice_MY7.h>

@implementation TCYGCApi (Mine)

#pragma mark - 用户相关
/// 获取用户信息
- (void)getUserInfo:(int64_t)userId {
    NSDictionary * param = @{
        @"userId" : @(userId),
    };
    [[[[[self makeParameters:param] makeReqOp:(GCReqOp_GetUserInfo)] makeDidSuccessHandler:^(MWResponseModel *response) {
        GCUserInfoModel *model = response.data;
        
        // 更新当前登录用户的信息
//        if (MWCache.user.userId == userId) MWCache.user = model.user;
        // 编辑资料同步数据
//        MWDS_Sync(model.user, avatar.nickname.school.signature.hometown.profession.height.emotionStatus.educationType.incomeLevel.weight.housingType.houseType.carType.introduction.label.voiceLen.voiceSignature.loc.noble);
        MWDS_Sync(model.user, avatar.nickname.school.signature.hometown.profession.height.emotionStatus.educationType.incomeLevel.weight.housingType.houseType.carType.introduction.label.voiceLen.voiceSignature.loc.vip.avatarFrame.bubbleFrame);
    }] makeDataClass:GCUserInfoModel.class] SOCKET];
}


- (void)getSingleUserInfo:(int64_t)userId
{
    NSDictionary * param = @{
        @"userId" : @(userId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_GetUserInfo)] SOCKET];
    
}

/// 获取用户详情信息
- (void)getUserInfoDetailWithUserId:(int64_t)userId access:(BOOL)access {
    if (userId == 0) {
        return;
    }
    NSLog(@"153-请求--------");
    NSDictionary * param = @{
        @"userId" : @(userId),
        @"access" : @(access)
    };
    [[[[[self makeParameters:param] makeReqOp:(GCReqOp_GetUserInfoDetail)] makeWillSuccessHandler:^(MWResponseModel *response) {
        // 更新当前登录用户的信息
        GCUserModel *user = MWCache.user;
        GCUserDetailModel *userDetail = response.data;
        if (!userDetail.user) {
            return;
        }
        userDetail.user.isAttention = userDetail.follow;
        userDetail.user.isFans = userDetail.followMe;
        userDetail.user.family = userDetail.family;
        userDetail.user.intimacy = userDetail.intimacy;
        userDetail.user.distance = userDetail.distance;
        userDetail.user.intiLevel = userDetail.intiLevel;
        userDetail.user.privacy = userDetail.privacy;
        userDetail.user.videoLink = userDetail.videoLink;
        userDetail.user.videoPhoto = userDetail.videoPhoto;
       
        //更新亲密度更新时间
        [GCApi updateUserIntimacyTime:userDetail.user];
        
        if (user.userId == userId) {
            user.isUpdateSuccess = YES;
            MWCache.user = userDetail.user;
            if (userDetail.family.familyId > 0) {
                userDetail.family.inFamily = YES;
                MWCache.user.family = userDetail.family;
                MWCache.user = MWCache.user;
                [GCApi.new getFamilyInfoWithFamilyId:userDetail.family.familyId];
            } else {
                ///删除群聊会话
                [GCDatabase deleteConversationType:GCConversationTypeGroupChat isDeleteMessages:YES];
            }
            if (MWCache.user.status == GCAccountStatusActiveAllBan) {
                NSString *uaccount = MWCache.user.account;
                [GCReportModuleService requestUserAccount:uaccount appealStatusComplete:^(GCAccountStatus status,id model, BOOL isCancel,NSString *account) {
                    if (status == GCAccountStatusActiveAllBan) {
                        if (isCancel) {
                            [GCModuleService logout];
                        } else {
                            [GCReportModuleService showAppealViewControllerWithModel:model targetAccount:account];
                        }
                    } else {
                        
                    }
                }];
            }
            [GCApi createWelcome];
        }
        
//        MWDS_Sync(userDetail.user, nickname.avatar.gender.account.ristStatus.status.muteStatus.birthDay.isPerfectInfo.wealth.charm.noble.phoneAuth.realAuth.idAuth.isAttention.isFans.intimacy.distance.intiLevel.loc.profession.noNew.privacy.revoked.ut);
       // [userDetail.user updateUseLevelTime];
       
        
        MWDS_Sync(userDetail.user, nickname.avatar.gender.account.ristStatus.status.muteStatus.birthDay.isPerfectInfo.wealth.charm.noble.phoneAuth.realAuth.idAuth.isAttention.isFans.intimacy.distance.intiLevel.loc.profession.noNew.privacy.revoked.videoLink.videoPhoto.vip.avatarFrame.bubbleFrame.highQuality);

    }] makeDataClass:GCUserDetailModel.class] SOCKET];
}

+(void)updateUserIntimacyTime:(GCUserModel *)model
{
    GCUserModel *dbUser = [GCDatabase getUserWithId:model.userId];
    
    if (dbUser.intiLevel == nil && model.intiLevel != nil) {
        [model updateUseLevelTime];
        return;
    }
    
    if ((dbUser.intiLevel.clientUpdateTime<=0) || (model.intiLevel.exp != dbUser.intiLevel.exp)) {
        
        [model updateUseLevelTime];

    }
}

/// 我的页面 好友 关注数等
- (void)getMyPage {
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_MyPage)] SOCKET];
}

/// 获取用户封禁状态
- (void)getUserBannedStatus {
    [[self makeReqOp:GCReqop_UserStatusCheck] SOCKET];
}

- (void)getVisiteMeInfo
{
    [[self makeReqOp:GCReqOp_VisiteMeInfo] SOCKET];
}

#pragma mark- Setting

/// 收费设置
/// @param type 类型 修改的内容
/// @param value type<int32>, 1:开启 0:关闭
- (void)setChargeWithType:(GCSettingChargeType)type value:(int32_t)value {
    NSDictionary * param = @{
        @"userId" : @(MWCache.user.userId),
        @"t" : @(type),
        @"value" : @(value),
    };
    [[[[self makeParameters:param] makeReqOp:(GCReqOp_ChargeSetting)] makeDidSuccessHandler:^(MWResponseModel *response) {
        
        GCSettingModel *model = MWCache.userSetting;

        switch (type) {
            case GCSettingChargeTypeMsgCoin:
                model.charge.msgCoin = value;
                break;
            case GCSettingChargeTypeRecVoice:
                model.charge.recvVoice = value;
                break;
            case GCSettingChargeTypeVoiceCoin:
                model.charge.voiceCoin = value;
                break;
            case GCSettingChargeTypeRecVideo:
                model.charge.recvVideo = value;
                break;
            case GCSettingChargeTypeVideoCoin:
                model.charge.videoCoin = value;
                break;
           
            default:
                break;
        }
        MWCache.userSetting = model;
    }] SOCKET];
}

/// 美颜设置
- (void)updateBeautySetting:(NSString *)beauty {
    NSDictionary * param = @{
        @"userId" : @(MWCache.user.userId),
        @"t" : @(1),
        @"value" : NoneNullString(beauty),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_BeautySetting)] SOCKET];
}

/// 贵族特权设置
/// @param type 类型 修改的内容
/// @param value type<int32>, 1:开启 0:关闭
- (void)setNobleWithType:(GCSettingNobleType)type value:(int32_t)value {
    NSDictionary * param = @{
        @"userId" : @(MWCache.user.userId),
        @"t" : @(type),
        @"value" : @(value),
    };
    [[[[self makeParameters:param] makeReqOp:(GCReqOp_NobleSetting)] makeDidSuccessHandler:^(MWResponseModel *response) {
        
        GCSettingModel *model = MWCache.userSetting;
        if (!model.noble) {
            model.noble = GCNobleSettingModel.new;
        }
        switch (type) {
            case GCSettingNobleTypeHideDistance:
                model.noble.hideDistance = value;
                break;
            case GCSettingNobleTypeHideVisit:
                model.noble.hideVisit = value;
                break;
            case GCSettingNobleTypeHideRank:
                model.noble.hideRank = value;
                break;
            case GCSettingNobleTypeHideInFamily:
                model.noble.hideInFamily = value;
                break;
            case GCSettingNobleTypeHideLiveRank:
                model.noble.hideLiveRank = value;
                break;
            case GCSettingNobleTypeHideGuardRank:
                model.noble.hideGuardRank = value;
                break;
            default:
                break;
        }
        MWCache.userSetting = model;
    }] SOCKET];
}

/// 隐私设置
/// @param type 类型 修改的内容
/// @param value type<int32>, 1:开启 0:关闭
- (void)setPrivateWithType:(GCSettingPrivacyType)type value:(int32_t)value {
    NSDictionary * param = @{
        @"userId" : @(MWCache.user.userId),
        @"t" : @(type),
        @"value" : [NSNumber numberWithInt:value],
    };
    [[[[self makeParameters:param] makeReqOp:(GCReqOp_PrivateSetting)] makeDidSuccessHandler:^(MWResponseModel *response) {
        
        GCSettingModel *model = MWCache.userSetting;
        switch (type) {
            case GCSettingPrivacyTypeHideGuardAngel:
                model.privacy.hideGuardAngel = value;
                break;
            case GCSettingPrivacyTypeHideGuardUser:
                model.privacy.hideGuardUser = value;
                break;
            case GCSettingPrivacyTypeHideWealth:
                model.privacy.hideWealth = value;
                break;
            case GCSettingPrivacyTypeHideMedal:
                model.privacy.hideMedal = value;
                break;
            case GCSettingPrivacyTypeHideGift:
                model.privacy.hideGift = value;
                break;
            case GCSettingPrivacyTypeHideDistance:
                model.privacy.hideDistance = value;
                break;
            case GCSettingPrivacyTypeHideRoam:
                model.privacy.useRoamGps = value;
                break;
            default:
                break;
        }
        MWCache.userSetting = model;
    }] SOCKET];
}

/// 通用设置
/// @param type 类型 修改的内容
/// @param value type<int32>, 1:开启 0:关闭
- (void)setCommontWithType:(GCSettingCommonType)type value:(int32_t)value {
    NSDictionary * param = @{
        @"userId" : @(MWCache.user.userId),
        @"t" : @(type),
        @"value" : [NSNumber numberWithInt:value],
    };
    [[[[self makeParameters:param] makeReqOp:(GCReqOp_CommontSetting)] makeDidSuccessHandler:^(MWResponseModel *response) {
        
        GCSettingModel *model = MWCache.userSetting;
        
        switch (type) {
            case GCSettingCommonTypeCupid:
                model.common.cupid = value;
                break;
            case GCSettingCommonTypeAutoPlay:
                model.common.autoPlay = value;
                break;
            case GCSettingCommonTypeShowIntimacy:
                model.common.showIntimacy = value;
                break;
            case GCSettingCommonTypeShowPoint:
                model.common.showPoint = value;
                break;
            case GCSettingCommonTypeVideoRecommend:
                model.common.videoRecommend = value;
                break;
            default:
                break;
        }
        MWCache.userSetting = model;
    }] SOCKET];
}

/// 新消息设置
/// @param type 类型 修改的内容
/// @param value type<int32>, 1:开启 0:关闭
- (void)setNewMsgNotiWithType:(GCSettingNtyType)type value:(int32_t)value {
    
    NSDictionary * param = @{
        @"userId" : @(MWCache.user.userId),
        @"t" : @(type),
        @"value" : [NSNumber numberWithInt:value],
    };
    [[[[self makeParameters:param] makeReqOp:(GCReqOp_NotiSetting)] makeDidSuccessHandler:^(MWResponseModel *response) {
            
        GCSettingModel *model = MWCache.userSetting;
        switch (type) {
            case GCSettingNtyTypeNewMsg:
                model.nty.newMsg = value;
                break;
            case GCSettingNtyTypeTopMsg:
                model.nty.topMsg = value;
                break;
            case GCSettingNtyTypeMsgDetail:
                model.nty.msgDetail = value;
                break;
            case GCSettingNtyTypeVoice:
                model.nty.voice = value;
                break;
            case GCSettingNtyTypeShake:
                model.nty.shake = value;
                break;
            case GCSettingNtyTypeCoin:
                model.nty.coin = value;
                break;
            case GCSettingNtyTypeAudioVideo:
                model.nty.audioVideo = value;
                break;
            default:
                break;
        }
        MWCache.userSetting = model;
    }] SOCKET];
}

/// 获取用户设置信息
- (void)getUserSetting {
    
    NSMutableDictionary * param = [NSMutableDictionary dictionary];
    [param setObject:[NSNumber numberWithBool:YES] forKey:@"charge"];
    [param setObject:[NSNumber numberWithBool:YES] forKey:@"beauty"];
    [param setObject:[NSNumber numberWithBool:YES] forKey:@"noble"];
    [param setObject:[NSNumber numberWithBool:YES] forKey:@"privacy"];
    [param setObject:[NSNumber numberWithBool:YES] forKey:@"common"];
    [param setObject:[NSNumber numberWithBool:YES] forKey:@"nty"];
    
    // 从缓存获取
    if (MWCache.userSetting.isUpdateSuccess) {
        MWResponseModel *model = MWResponseModel.new;
        model.code = GCResponseCodeSuccess;
        model.data = MWCache.userSetting;
        if (self.success) self.success(model);
        if (self.completion) self.completion(model);
        return;
    }
    // 从接口获取
    [[[[[self makeParameters:param] makeReqOp:(GCReqOp_GetSetting)] makeWillSuccessHandler:^(MWResponseModel *response) {
        
        GCSettingModel *model = response.data;
        if (MWCache.user.userId && MWCache.user.isPerfectInfo) {
            model.isUpdateSuccess = YES;
        } else {
            model.isUpdateSuccess = NO;
        }
        // 更新美颜参数，并重置相芯SDK美颜
        
        MWCache.beauty = [GCBeautyModel.class yy_modelWithJSON:model.beauty.beauty];
        if (model.beauty.beauty) {
            GCBeautyModel *bbModel = [GCBeautyModel.class yy_modelWithJSON:model.beauty.beauty];
            if(![model.beauty.beauty containsString:@"beautyEnable"]){
                bbModel.beautyEnable = YES;
            }
            MWCache.beauty = bbModel;
        }else{
           GCBeautyModel *beauty = MWCache.beauty;
           beauty.beautyEnable = YES;;
           MWCache.beauty = beauty;
        }

        //MWCache.beauty = [GCBeautyModel.class yy_modelWithJSON:model.beauty.beauty];
        dispatch_async(dispatch_get_global_queue(0, 0), ^{
            [GCRtcModuleService updateBeauty:GCBeautyModel.getCurrentBeauty makeup:GCBeautyModel.getCurrentMakeup];
        });
        model.beauty = nil;
        MWCache.userSetting = model;
        
    }] makeDataClass:GCSettingModel.class] SOCKET];
}

/// 收费设置列表
- (void)getChargeSettingList {
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_GetChargeSettingsList)] SOCKET];
}


- (void)getLevelPriceInfo
{
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_LevelPriceInfo)] SOCKET];
}

/// 更新用户信息
/// @param type 类型 修改的内容
- (void)setUpdateUserInfoWithType:(GCUpdateUserInfoType)type content:(id)content{
    NSString *value = @"";
    if ([content isKindOfClass:[NSString class]]) {
        value = content;
    }
    NSDictionary * param = @{
        @"filed" : @(type),
        @"value" : value,
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_UpdateInfo)] SOCKET];
}

/// 设置邀请码
/// @param inviteCode 邀请码
- (void)setInviteCode:(NSString *)inviteCode {
    NSDictionary *param = @{
        @"inviteCode":NoneNullString(inviteCode),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_SetInviteCode)] SOCKET];
}

#pragma mark- 充值相关
/// 充值页面信息
- (void)getRechargeInfo {

    [[self makeReqOp:(GCReqOp_RechargeInfo)] SOCKET];
}

///充值预下单
/// @param method 方式
/// @param productID 产品id
/// @param productUpdateTime 时间
/// @param frontPage 前项页面
- (void)getRechargeOrderInfoWithMethod:(GCRechargeMethodType)method productID:(int64_t)productID productUpdateTime:(int64_t)productUpdateTime frontPage:(NSString *)frontPage {
    
    NSDictionary * param = @{
        @"method" : @(method),
        @"productID" : @(productID),
        @"productUpdateTime" : @(productUpdateTime),
        @"frontPage" : NoneNullString(frontPage)
    };
    
    [[[self makeParameters:param] makeReqOp:(GCReqOp_RechargePre)] SOCKET];
}


/// 金币记录
/// @param pos pos
/// @param size size
- (void)getCoinHisWithPos:(int64_t)pos size:(int32_t)size {

    NSDictionary * param = @{
        @"pos" : @(pos),
        @"size" : @(size),
    };
    
    [[[self makeParameters:param] makeReqOp:(GCReqOp_CoinRecord)] SOCKET];
    
}



/// 钱包余额
- (void)getWalletBalance {
    [[[self makeReqOp:(GCReqOp_Wallet)] makeDataClass:GCWallet.class] SOCKET];
}
- (void)getWalletBalanceHefu {
    [[self makeReqOp:(GCReqOp_Wallet_hefu)] SOCKET];
}

/// 苹果支付校验
/// @param receiptData 收到的数据
/// @param orderNo 第一步预下单的单号
/// @param transactionID 苹果支付完成的单号
- (void)iapVerWithReceiptData:(NSString *)receiptData
                      orderNo:(NSString *)orderNo
                transactionID:(NSString *)transactionID {
    
    NSDictionary * param = @{
        @"receiptData" : receiptData,
        @"orderNo" : NoneNullString(orderNo),
        @"transactionID" : transactionID,
    };
    [[[[self makeParameters:param] makeWillSuccessHandler:^(MWResponseModel *response) {
       // [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_RechargeSuccess object:nil];
    }] makeReqOp:(GCReqOp_IapVer)] SOCKET];
    
}

#pragma mark- 提现
/// 积分记录
/// @param pos pos
/// @param size size
- (void)getPointHisWithPos:(int64_t)pos size:(int32_t)size {
    NSDictionary * param = @{
        @"pos" : @(pos),
        @"size" : @(size),
    };
    
    [[[self makeParameters:param] makeReqOp:(GCReqOp_PointRecordList)] SOCKET];
}

/// 提现商品列表
- (void)getWithdrawList:(NSInteger)type {

    NSDictionary * param = @{
        @"type" : @(type),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_Wallet_productList)] SOCKET];
}

/// 获取提现记录详情
/// @param recordId 记录id
- (void)getWithdrawDetailWithRecordId:(int64_t)recordId {
    NSDictionary * param = @{
        @"recordId" : @(recordId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_GetWithdrawDetail)] SOCKET];
}



/// 获取提现记录
/// @param orderId  上一页最后的订单编号
/// @param limit 一页的数量
- (void)getWithDrawRecordList:(int64_t)orderId limit:(int32_t)limit
{
    NSDictionary *param = @{
       // @"orderId" : @(orderId),
      //  @"limit":@(limit)
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_WithdrawRecordReq)] SOCKET];
}

#pragma mark - 上传头像
-(void)uploadImage:(UIImage *)headerImage progress:(GCProgressBlock)progress completion:(void (^)(NSString *url))completion{
//    NSData *imagedata = UIImagePNGRepresentation(headerImage);
    NSData *imagedata = [UIImage lubanCompressImage:headerImage];
    [GCApi uploadFileWithData:imagedata filePath:@"" fileType:GCFileTypeImage bucketType:GCOssBucketType_Common progress:^(float progress) {
        progress = progress;
    } completion:^(MWResponseModel *response) {
        GCLog(@"%@",response);
        !completion ?: completion(response.data);
    }];
}
/// 上传头像（有返回错误码的）
-(void)uploadHeaderImage:(UIImage *)headerImage progress:(GCProgressBlock)progress completion:(MWResponseBlock)completion{
    NSData *imagedata = [UIImage lubanCompressImage:headerImage threshouldSize:200];
    [GCApi uploadFileWithData:imagedata filePath:@"" fileType:GCFileTypeImage bucketType:GCOssBucketType_Common progress:^(float progress) {
        progress = progress;
    } completion:^(MWResponseModel *response) {
        GCLog(@"%@",response);
        completion(response);
    }];
}
// 上传自我介绍图片
-(void)uploadIntroduceImage:(UIImage *)image progress:(GCProgressBlock)progress completion:(void (^)(NSString *url))completion{
//    NSData *imagedata = UIImagePNGRepresentation(image);
    NSData *imagedata = [UIImage lubanCompressImage:image];
    [GCApi uploadFileWithData:imagedata filePath:@"" fileType:GCFileTypeImage bucketType:GCOssBucketType_Album progress:^(float progress) {
        progress = progress;
    } completion:^(MWResponseModel *response) {
        GCLog(@"%@",response);
        !completion ?: completion(response.data);
    }];
}

/// 标签列表
- (void)getUserLabelList{
    [[self makeReqOp:GCReqOp_UserLabel] SOCKET];
}

/// 获取语音签名状态
- (void)getVoiceSignRecordStatus{
    [[self makeReqOp:GCReqOp_VoiceSignStatus] SOCKET];
}

/// 获取语音签名文本
- (void)getVoiceSignRecordText{
    [[self makeReqOp:GCReqOp_VoiceSignText] SOCKET];
}

/// 上传语音签名
- (void)setVoiceSignRecordWithText:(NSString *)text voiceUrl:(NSString *)voiceUrl len:(int32_t)len {
    NSDictionary * param = @{
        @"text" : NoneNullString(text),
        @"voiceSrc" : NoneNullString(voiceUrl),
        @"duration": @(len)
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_VoiceSignUpload)] SOCKET];
}
// 上传语音签名文件/自定义语音搭讪语
-(void)uploadVoiceSignFileData:(NSData *)fileData progress:(GCProgressBlock)progress completion:(void (^)(NSString *url))completion{
    [GCApi uploadFileWithData:fileData filePath:@"" fileType:GCFileTypeVoice bucketType:GCOssBucketType_VoiceSignature progress:^(float progress) {
        progress = progress;
    } completion:^(MWResponseModel *response) {
        GCLog(@"%@",response);
        !completion ?: completion(response.data);
    }];
}

/// 是否已点赞(语音签名)
/// @param userId 用户id
- (void)getVoiceSignIsPraised:(int64_t)userId {
    NSDictionary * param = @{
        @"id" : @(userId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_VoiceSignIsPraised)] SOCKET];
}

/// 点赞(语音签名)
/// @param userId 用户id
- (void)voiceSignPraise:(int64_t)userId {
    NSDictionary * param = @{
        @"id" : @(userId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_VoiceSignPraise)] SOCKET];
}

// 上传图片搭讪文件/自定义图片搭讪语
-(void)uploadAccostImage:(UIImage *)accostImage progress:(GCProgressBlock)progress completion:(void (^)(NSString *url))completion{
    NSData *imagedata = [UIImage lubanCompressImage:accostImage];
    [GCApi uploadFileWithData:imagedata filePath:@"" fileType:GCFileTypeImage bucketType:GCOssBucketType_AccostImage progress:^(float progress) {
        progress = progress;
    } completion:^(MWResponseModel *response) {
        GCLog(@"%@",response);
        !completion ?: completion(response.data);
    }];
}

#pragma mark- 照片相关

/// 添加照片
/// @param src 路径
- (void)addPhotoWithSrc:(NSString *)src {
    NSDictionary * param = @{
        @"src" : src,
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_PhotoAdd)] SOCKET];
}

/// 删除照片
/// @param position 位置
- (void)deletePhotoWithPosition:(int64_t)position {
    NSDictionary * param = @{
        @"position" : @(position),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_PhotoDelete)] SOCKET];
}

/// 换顺序的两张图片的position
/// @param changeId 目标id
/// @param position 新的位置
- (void)changePhotoPosWithChangeId:(int64_t)changeId position:(int32_t)position {
    NSDictionary * param = @{
        @"changeId" : @(changeId),
        @"position": @(position),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_PhotoPozDrag)] SOCKET];
}


/// 获取个人相册图片
/// @param pos 位置
/// @param size 尺寸
/// @param userId 用户
- (void)getPhotoListWithPos:(int64_t)pos size:(int64_t)size userId:(int64_t)userId {
    NSDictionary * param = @{
        @"pos" : @(pos),
        @"size" : @(size),
        @"userId" : @(userId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_PhotoList)] SOCKET];
}

/// 真人照片列表
- (void)getRealPhotoListWithUserId:(int64_t)userId {
    NSDictionary * param = @{
        @"userId" : @(userId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_RealPhotoList)] SOCKET];
}

#pragma mark- 认证
/// 检查阿里云设备指纹是否一致
- (void)authAliyunDeviceToken:(NSString *)deviceToken {
    [[[self makeParameters:@{@"fingerprintToken" : NoneNullString(deviceToken)}] makeReqOp:(GCReqOp_AuthAliyunDeviceToken)] SOCKET];
}

/// 更新阿里云设备指纹
- (void)updateAliyunDeviceToken:(NSString *)deviceToken certifyId:(NSString *)certifyId orderNo:(NSString *)orderNo deviceId:(NSString *)deviceId {
    NSDictionary * param = @{
        @"fingerprint" : NoneNullString(deviceToken),
        @"certifyId" : NoneNullString(certifyId),
        @"orderNo" : NoneNullString(orderNo),
        @"deviceId" : NoneNullString(deviceId),
        
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_UpdateAliyunDeviceToken)] SOCKET];
}

/// 获取实名认证token
/// @param name 名字
/// @param idCardNum 身份证号
- (void)getRealAuthVertifyTokenWithName:(NSString *)name idCardNum:(NSString *)idCardNum meta:(NSDictionary *)meta type:(GCAliyunAuthType)type {
    NSDictionary * param = @{
        @"name" : NoneNullString(name),
        @"idCardNum" : NoneNullString(idCardNum),
        @"meta" : meta ?: @{},
    };
    [[[self makeParameters:param] makeReqOp:(type == GCAliyunAuthTypeReal ? GCReqOp_GetAuthUserToken : GCReqOp_GetAliyunAuthToken)] SOCKET];
}

/// 获取实名认证结果
/// @param certifyId certifyId
- (void)getIdAuthResultWithCertifyId:(NSString *)certifyId orderNo:(NSString *)orderNo {
    NSDictionary * param = @{
        @"certifyId" : NoneNullString(certifyId),
        @"orderNo" : NoneNullString(orderNo),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_GetAuthUserResult)] SOCKET];
}

/// 人脸认证
/// @param photo 人脸图片
- (void)getRealfaceWithPhotoUrl:(NSString *)photo {
    NSDictionary * param = @{
        @"photo" : NoneNullString(photo),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_AuthUserFaceCheck)] SOCKET];
}

/// 获取认证列表
- (void)getAuthList {
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_GetMyAuthList)] SOCKET];
}

#pragma mark - 贵族相关
/// 获取贵族列表
- (void)getNobleList {
    [[self makeReqOp:(GCReqOp_GetNobleList)] SOCKET];
}

///购买贵族预下单
/// @param method 方式
/// @param productID 产品id
/// @param productUpdateTime 时间
/// @param targetUserId 赠送目标id (为自己买传0)
- (void)getNobleOrderInfoWithMethod:(GCRechargeMethodType)method
                          productID:(int64_t)productID
                  productUpdateTime:(int64_t)productUpdateTime
                       targetUserId:(int64_t)targetUserId {
    NSDictionary * param = @{
        @"method" : @(method),
        @"productID" : @(productID),
        @"productUpdateTime" : @(productUpdateTime),
        @"target": @(targetUserId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_GetNobleOrder] SOCKET];
}

/// 购买贵族苹果支付校验
/// @param receiptData 收到的数据
/// @param orderNo 第一步预下单的单号
/// @param transactionID 苹果支付完成的单号
- (void)nobleIapVerWithReceiptData:(NSString *)receiptData
                           orderNo:(NSString *)orderNo
                     transactionID:(NSString *)transactionID {
    NSDictionary * param = @{
        @"receiptData" : receiptData,
        @"orderNo" : orderNo,
        @"transactionID" : transactionID,
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_PayNobleOrder] SOCKET];
    
}

#pragma mark-

/// 获取任务列表
- (void)getTaskList {
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_GetTaskList)] SOCKET];
}

#pragma mark -- 谁看过我/我看过谁
/// 获取列表 谁看过我/我看过谁
/// @param isMine 是我发出的（YES：我看过谁）
/// @param size 分页大小
/// @param pos 上一页的访问位置(取接口返回的nextpos)
-(void)getVisitHistoryWithIsMine:(BOOL)isMine size:(int32_t)size pos:(int64_t)pos{
    NSDictionary * param = @{
        @"pos" : @(pos),
        @"size" : @(size),
        @"mine" : @(isMine),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_GetVisitHistory)] SOCKET];
}


#pragma mark -- 守护相关
/// 获取守护列表
/// @param type 守护方向
/// @param ft 页面来源（守护榜单需要传1）
/// @param userId 要看的用户
/// @param size 分页大小
/// @param pos 上一页的访问位置(取接口返回的nextpos)
-(void)getGuardianListWithType:(GCGuardianType)type ft:(int32_t)ft userId:(int64_t)userId size:(int32_t)size pos:(int64_t)pos{
    NSDictionary * param = @{
        @"pos" : @(pos),
        @"size" : @(size),
        @"userId" : @(userId),
        @"t" : @(type),
        @"ft": @(ft),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_GuardianList)] SOCKET];
}

/// 清除守护
/// @param userId 主动守护方
/// @param targetId 被守护者
-(void)getGuardianClearWithUserId:(int64_t)userId targetId:(int64_t)targetId{
    NSDictionary * param = @{
        @"userId" : @(userId),
        @"targetId" : @(targetId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_GuardianClear)] SOCKET];
}
/// 成为守护天使条件
/// @param userId 对象
-(void)getGuardianBecomeConditionWithUserId:(int64_t)userId{
    NSDictionary * param = @{
        @"userId" : @(userId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_GuardianBecomeCondition)] SOCKET];
}
/// 成为守护天使
/// @param userId 对象
-(void)getGuardianBecomeWithUserId:(int64_t)userId{
    NSDictionary * param = @{
        @"userId" : @(userId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_GuardianBecome)] SOCKET];
}

/// 匿名守护
/// @param userId 对象
/// @param isAnonymous YES：匿名；NO：取消匿名
-(void)getGuardianAnonymousWithUserId:(int64_t)userId isAnonymous:(BOOL)isAnonymous{
    NSDictionary * param = @{
        @"userId" : @(userId),
        @"anonymous" : @(isAnonymous),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_GuardianAnonymous)] SOCKET];
}

/// 守护天使信息
/// @param userId 对象
-(void)getGuardianInfoWithUserId:(int64_t)userId{
    NSDictionary * param = @{
        @"userId" : @(userId),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_GuardianInfo)] SOCKET];
}

#pragma mark- Other

/// 任务签到
- (void)taskSignIn {
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_TaskSignIn)] SOCKET];
}

/// 获取任务签到列表
- (void)getSignInList {
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_GetTaskSignInList)] SOCKET];
}

/// 获取10天任务签到列表
- (void)getTenDaySignList
{
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_GetTaskSignInListNew)] SOCKET];
}

/// 获取banner
/// @param type 类型
- (void)getBannerListWithType:(GCBannerType)type {
    NSDictionary * param = @{
        @"bt" : @(type),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_GetBannerList)] SOCKET];
}
#pragma mark - 注销账号
-(void)setWirteOffAccount{
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_WriteOffAccount)] SOCKET];
}

#pragma mark - 搭讪语相关

// 获取用户自定义搭讪语列表
-(void)getAccostList{
//    [[[self makeParameters:nil] makeReqOp:(GCReqOp_AccostList)] SOCKET];
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_AccostList_userPickupV2)] SOCKET];
}

/// 设置搭讪语
/// @param operateType  操作类型：增删改
/// @param accostType  搭讪类型
/// @param content  内容（文本/语音地址）
/// @param duration  语音时长(毫秒)
-(void)updateAccostWithOperateType:(GCOperateType)operateType accostType:(GCAccostType)accostType content:(NSString *)content rid:(int)rid duration:(int32_t)duration{
    NSDictionary * param = @{
        @"operate" : @(operateType),
        @"type" : @(accostType),
        @"content" : NoneNullString(content),
        @"id" : @(rid),
        @"duration" : @(duration),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_UpdateAccost_userChangePickupV2)] SOCKET];
}

-(void)choiceUserPickupAccostType:(GCAccostType)accostType rid:(int)rid{
    NSDictionary * param = @{
        @"type" : @(accostType),
        @"id" : @(rid)
    };
    [[[self makeParameters:param] makeReqOp:(GCReqop_ChoiceUserPickup)] SOCKET];
}

///上传日志
- (void)uploadLogWithUrl:(NSString *)url {
    
    [[[self makeParameters:@{@"url":url}] makeReqOp:(GCReqOp_UploadLog)] SOCKET];
    
}

#pragma mark - 收益
/// 获取分享页面的邀请收益明细（近一个月）
- (void)getInviceIncome:(int64_t)userId num:(int32_t)number {
    [[[self makeParameters:@{@"userId" : @(userId) , @"dayNum":@(number)}] makeReqOp:(GCReqOp_GetInviceIncome)] SOCKET];
}

- (void)getInviceIncomeSelf:(int32_t)number {
    [[[self makeParameters:@{@"dayNum":@(number)}] makeReqOp:(GCReqOp_GetInviceIncome)] SOCKET];
}
#pragma mark - vip 相关


/// 获取vip商品列表
- (void)getVipProductList {
    [[self makeReqOp:(GCReqOp_VipOrderList)] SOCKET];
}

///购买Vip预下单
/// @param method 方式
/// @param productID 产品id
/// @param productUpdateTime 时间
/// @param targetUserId 赠送目标id (为自己买传0)
- (void)getVipOrderInfoWithMethod:(GCRechargeMethodType)method
                          productID:(int64_t)productID
                  productUpdateTime:(int64_t)productUpdateTime
                       targetUserId:(int64_t)targetUserId {
    NSDictionary * param = @{
        @"method" : @(method),
        @"productID" : @(productID),
        @"productUpdateTime" : @(productUpdateTime),
        @"target": @(targetUserId),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_VipOrderPre] SOCKET];
}


#pragma mark - 位置漫游

- (void)queryRoamInfo
{
    [[self makeReqOp:GCReqOp_QueryRoamMsgRsp] SOCKET];
}

- (void)updateRoamInfo
{
    [[self makeReqOp:GCReqOp_UpdateRoamReq] SOCKET];
}

#pragma mark - 亲密度联系方式

// 获取联系方式
- (void)linkGetUserAccount:(int64_t)targetId
{
    [[[self makeParameters:@{@"targetId":@(targetId)}] makeReqOp:(GCReqOp_LinkGetUserAccount)] SOCKET];
}

//设置联系方式
- (void)linkSetUserAccount:(NSString *)account
{
    [[[self makeParameters:@{@"account":account}] makeReqOp:(GCReqOp_LinkSetUserAccount)] SOCKET];
}

// 邀请用户设置联系方式
- (void)linkInviteSetAccount:(int64_t)targetId
{
    [[[self makeParameters:@{@"targetId":@(targetId)}] makeReqOp:(GCReqOp_LinkInviteSetAccount)] SOCKET];
}



///同意发送联系方式
/// - Parameter targetId: 对方userid
- (void)agreeSendContactAccount:(int64_t)targetId
{
    [[[self makeParameters:@{@"targetId":@(targetId)}] makeReqOp:(GCReqOp_AgreeSendContactInfo)] SOCKET];
}


/// 申请联系方式
/// - Parameter targetId: 申请联系方式
- (void)applyContactAccount:(int64_t)targetId
{
    [[[self makeParameters:@{@"targetId":@(targetId)}] makeReqOp:(GCReqOp_ApplyContactInfo)] SOCKET];
}

// 获取守护天使积分信息
- (void)guardAngelGet:(int64_t)targetId
{
    [[[self makeParameters:@{@"targetId":@(targetId)}] makeReqOp:(GCReqOp_GuardAngelGet)] SOCKET];
}

#pragma mark -视频秀

- (void)getVideoShowInfo
{
    [[self makeReqOp:GCReqOp_GetVideoShow] SOCKET];
}

- (void)uploadVideoInfo:(NSString *)videoUrl coverUrl:(NSString *)coverUrl
{
    [[[self makeParameters:@{@"videoUrl":videoUrl,@"videoPic":coverUrl}] makeReqOp:(GCReqOp_UpVideoShow)] SOCKET];
}

#pragma mark - 我的背包

- (void)getMyAllKnapsackDatas
{
    [[self makeReqOp:GCReqOp_GetMyAllKnapsack] SOCKET];
}


- (void)getMyAllGiftDatas
{
    [[self makeReqOp:GCReqOp_GetMyAllGift] SOCKET];
}


- (void)getMyAllPropDatas
{
    [[self makeReqOp:GCReqOp_GetMyProp] SOCKET];
}


- (void)getMyAllMemberDatas
{
    [[self makeReqOp:GCReqOp_GetMyAllMember] SOCKET];
}


- (void)getMyAllDecorationDatas
{
    [[self makeReqOp:GCReqOp_GetMyAllSecoration] SOCKET];
}


- (void)useDecoration:(int64_t)decorationId kind:(int64_t)kind
{
    NSDictionary * param = @{
        @"itemId" : @(decorationId),
        @"type" : @(kind),
    };
    
    [[[self makeParameters:param] makeReqOp:GCReqOp_GetUseDecoration] SOCKET];
}

// 开宝箱
- (void)openTreasureBox
{
    [[self makeReqOp:GCReqOp_OpenTreasureBox] SOCKET];
}


// 是否冻结
-(void)requestFreezeWithDrawal
{
    [[self makeReqOp:GCReqOp_FreezeWithDrawal] SOCKET];
}

// 用户收益明细
- (void)requestUserIncomeStatics
{
    [[self makeReqOp:GCReqOp_UserIncomeStatics] SOCKET];
}


//今日活跃
- (void)requestUserActiveStatics
{
    [[self makeReqOp:GCReqOp_UserActiveStatics] SOCKET];
}

@end

//
//  GCMessageContent.m
//  GCPublic
//
//  Created by alfie on 2022/2/12.
//

#import "Model+WCDB.h"
#import "GCMessageContent.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCDataBase.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMsgQuestionModel.h>

#import "GCRoomMessageContent.h"
#import "GCTVMessageContent.h"
#import "AttributedStringCommon.h"

@implementation GCMessagePunishmentContent

@end
#pragma mark - 🌺🌺文件消息
@implementation GCFileMessageContent

/// 消息类型
//- (GCMessageType)msgType {
//    return GCMessageType_File;
//}

- (void)configUrl:(NSString *)urlString {
    if (![urlString isKindOfClass:NSString.class]) return;
    if ([urlString containsString:NSHomeDirectory()]) {
        self.localUrl = urlString;
        self.relativePath = [urlString componentsSeparatedByString:NSHomeDirectory()].lastObject;
    } else if (![NSURL URLWithString:urlString].scheme) {
        self.relativePath = urlString;
    } else {
        self.remoteUrl = urlString;
    }
}

- (NSString *)localUrl {
    if (!_localUrl && _relativePath.length) {
        _localUrl = [NSString stringWithFormat:@"%@%@", NSHomeDirectory(), self.relativePath];
    }
    return _localUrl;
}

@end


#pragma mark - 🌺🌺消息体基类
@implementation GCMessageContent


#pragma mark - Getter
- (GCSystemContentType)type {
    return GCSystemContentType_Default;
}

- (NSString *)contentClass {
    if (!_contentClass) {
        _contentClass = NSStringFromClass(self.class);
    }
    return _contentClass;
}

- (id)archivedWCTValue {
    return [self yy_modelToJSONString];
}

+ (WCTColumnType)columnTypeForWCDB {
    return WCTColumnTypeString;    // 类型为String
}

+ (instancetype)unarchiveWithWCTValue:(WCTValue *)value {
    NSDictionary *dic = [NSDictionary dictionaryWithJson:value deleteSpecialChar:NO];
    NSString *contentClass = dic[@"contentClass"];
    if (!value || !contentClass) return nil;
    return [NSClassFromString(contentClass) yy_modelWithJSON:value];
}

/// 将content转成接口传输用的json字符串
- (NSString *)modelToDto {
    NSMutableDictionary *dic = [self.yy_modelToJSONObject mutableCopy];
    [dic setValue:nil forKey:@"contentClass"];
    return [dic.yy_modelToJSONString stringByReplacingOccurrencesOfString:@"\\/" withString:@"/"];
}

/// 根据会话类型和消息类型，返回对应的content的类型
+ (Class)contentClassForMsgType:(GCMessageType)msgType contentType:(GCSystemContentType)contentType {
    
    switch (msgType) {
            // 文本消息
        case GCMessageType_Text:
            return GCTextMessageContent.class;
            
            // @ 消息
        case GCMessageType_At:
            return GCATMessageContent.class;
            
            // 图片消息
        case GCMessageType_Image:
            return GCImageMessageContent.class;
        case GCMessageType_Image_fen:
            return GCImagefenMessageContent.class;
        case GCMessageType_wish:
            return GCWishMessageContent.class;
        case GCMessageType_levelup:
            return GCWishMessageContent.class;
            // 视频消息
        case GCMessageType_Video:
            return GCVideoMessageContent.class;
            
            // 语音消息
        case GCMessageType_Voice:
            return GCVoiceMessageContent.class;
        
            // 回复消息
        case GCMessageType_Reply:
            return GCReplyMessageContent.class;
        
            // 礼物消息
        case GCMessageType_Gift:
        case GCMessageType_GiftNew:
            return GCGiftMessageContent.class;
            
            // 红包消息
        case GCMessageType_Redpacket:
            return GCRedPacketMessageContent.class;
            
            // 问答消息
        case GCMessageType_QuestionAnswer:
            return GCQuestionAnswerMessageContent.class;
            
            // 家族邀请消息
        case GCMessageType_FamilyInvite:
            return GCFamilyInviteMessageContent.class;
            
            // 语聊房邀请消息
        case GCMessageType_InviteFriendJoinRoom:
        case GCMessageType_InviteFriendJoinPlayRoom:
            return GCAudioRoomInviteMessageContent.class;
            
            // 空投消息
        case GCMessageType_AirDrop:
            return GCAirDropMessageContent.class;
            
            // 动态私信消息
        case GCMessageType_Moment:
            return GCMomentMessageContent.class;
            
            // 赠送贵族消息
        case GCMessageType_PresentNobel:
            return GCPresentNobelMessageContent.class;
           
            // 骰子消息
        case GCMessageType_Dice:
            return GCDiceMessageContent.class;
            
            // 猜拳消息
        case GCMessageType_FingerGuessing:
            return GCFingerGuesssingMessageContent.class;
            
            // 已读消息通知
        case GCMessageType_ReceivedMessageRead:
            return GCReadMessageContent.class;
            
            // 音视频消息
        case GCMessageType_RtcAudio:
        case GCMessageType_RtcVideo:
        case GCMessageType_AudioEnergy:
        case GCMessageType_VideoEnergy:
            return GCRtcMessageContent.class;
            
        case GCMessageType_NewMatchMsg:
        case GCMessageType_TerminaMatchMsg:
            return GCMatchMessageContent.class;
            
        case GCMessageType_RtcInvite:
            return GCRtcInviteMessageContent.class;
            
            // 语聊房消息
        case GCMessageType_AudioRoom:
            switch (contentType) {
                    // 其他无法识别的消息
                case GCSystemContentType_Room_TV:
                    return GCTVMessageContent.class;
                    break;
                default:
                    return GCRoomMessageContent.class;
            }
            break;
            // 小秘书系统消息
        case GCMessageType_System1000:
            return GCSystem1000TipMessageContent.class;
            //活动助手消息
        case GCMessageType_Assistant:
            return GCAssistantMessageContent.class;
            
        case GCMessageType_System10001:{
            if (contentType == GCSystemContentType_MomentCardInfo ||
                contentType ==GCSystemContentType_MomentCardInfo_DisplayList ) {
                return GCMomentCardInfoMessageContent.class;
            }else{
                return GCServiceTipMessageContent.class;
            }
        }
        
            //亲密度通知
        case GCMessageType_System10002:{
            
            return GCServiceTipMessageContent.class;
        }
           
           // return GCAlertStyleMessageContent.class;
            
            
            // 系统消息及其他无法识别的消息，根据contentType判断
        default:
            switch (contentType) {
                    //系统提示
                case GCSystemContentType_Service:
                case GCSystemContentType_RedpacketByRecive:
                case GCSystemContentType_CoinBack:
                case GCSystemContentType_CoinReceiv:
                case GCSystemContentType_Cupid:
                case GCSystemContentType_FamilyDiss:
                case GCSystemContentType_HeartBeat:
                case GCSystemContentType_FamilyOut:
                case GCSystemContentType_JoinFamily:
                case GCSystemContentType_FamilyAnn:
                case GCSystemContentType_ExitFamily:
                case GCSystemContentType_CreateFamily:
                case GCSystemContentType_ApplySucFamily:
                case GCSystemContentType_TransferFamily:
                case GCSystemContentType_VisitorOutFamily:
                case GCSystemContentType_VoiceSignFamily:
                case GCSystemContentType_FamilyMute:
                case GCSystemContentType_FamilyDisMute:
                case GCSystemContentType_FamilyJobSet:
                case GCSystemContentType_FamilyJobRev:
                case GCSystemContentType_VideoRecommendAgree:
                case GCSystemContentType_VideoRecommendReject:
                    return GCServiceTipMessageContent.class;
                    
                    // 活动飘屏通知
                case GCSystemContentType_ActivityGlobalNotice:
                    return GCActivityGlobalNoticeMessageContent.class;
                    
                    // 系统消息及其他无法识别的消息
                    
                default:
                    break;
            }
    }
    return GCSystemMessageContent.class;
}


#pragma mark - 构造消息content
///// 构造系统消息content
//+ (__kindof GCMessageContent *)contentWithSystemContent:(__kindof GCMessageContent *)content {
//    GCSystemMessageContent *content = [GCSystemMessageContent new];
//    content.content = content;
//    return content;
//}

/// 构造文本消息content (emoji表情消息也属于文本消息）
+ (instancetype)contentWithText:(NSString *)text {
    GCTextMessageContent *content = [GCTextMessageContent new];
    content.text = text;
    return content;
}

+ (__kindof GCMessageContent *)contentWithText:(NSString *)text memberIds:(NSString *)memberIds {
    if (!memberIds.length) {
        return [GCMessageContent contentWithText:text];
    }
    GCATMessageContent *content = [GCATMessageContent new];
    content.text = text;
    content.memberId = memberIds;
    return content;
}

/// 构造语音消息content
+ (instancetype)contentWithVoice:(id)voice duration:(int)duration {
    GCVoiceMessageContent *content = [GCVoiceMessageContent new];
    content.duration = duration;
    [content configUrl:voice];
    return content;
}

/// 构造图片消息content
+ (instancetype)contentWithImage:(id)image size:(CGSize)size fileLength:(NSInteger)fileLength original:(BOOL)original {
    GCImageMessageContent *content = [GCImageMessageContent new];
    content.width = size.width;
    content.height = size.height;
    content.fileLength = fileLength;
    content.original = original;
    [content configUrl:image];
    return content;
}
+ (instancetype)contentWithImagefen:(id)image size:(CGSize)size fileLength:(NSInteger)fileLength original:(BOOL)original {
    GCImagefenMessageContent *content = [GCImagefenMessageContent new];
    content.width = size.width;
    content.height = size.height;
    content.fileLength = fileLength;
    content.original = original;
    [content configUrl:image];
    return content;
}

/// 构造视频消息content
+ (instancetype)contentWithVideo:(id)video coverImage:(NSString *)coverImage size:(CGSize)size fileLength:(NSInteger)fileLength duration:(int)duration {
    GCVideoMessageContent *content = [GCVideoMessageContent new];
    content.width = size.width;
    content.height = size.height;
    content.fileLength = fileLength;
    content.duration = duration;
    [content configUrl:video];
    
    if ([coverImage isKindOfClass:NSString.class]) {
        if ([coverImage containsString:NSHomeDirectory()]) {
            content.localCoverUrl = coverImage;
            content.coverRelativePath = [coverImage componentsSeparatedByString:NSHomeDirectory()].lastObject;
        } else if (![NSURL URLWithString:coverImage].scheme) {
            content.coverRelativePath = coverImage;
        } else {
            content.remoteCoverUrl = coverImage;
        }
    }
    return content;
}

/// 构造音视频通话消息content
+ (__kindof GCMessageContent *)contentWithRtcCallType:(GCCallType)type event:(GCRtcEvent)event room:(NSString *)room token:(NSString *)token callTime:(int64_t)callTime callerId:(int64_t)callerId cameraEnable:(BOOL)cameraEnable {
    GCRtcMessageContent *content = [GCRtcMessageContent new];
    content.callType = type;
    content.event = event;
    content.roomId = room;
    content.token = token;
    content.callTime = callTime;
    content.callerId = callerId;
    content.cameraEnable = cameraEnable;
    return content;
}

/// 构造回复消息content
+ (instancetype)contentWithReplyMsgID:(int64_t)reMsgId msgType:(GCMessageType)reType msgSendId:(int64_t)reMsgSendId msgTime:(int64_t)reTime msgContent:(NSString *)reContent sendMessageContent:(GCMessageContent *)sendContent{
    
    GCReplyMessageContent *content = [GCReplyMessageContent new];
    content.sendTime = reTime;
    content.senderId = reMsgSendId;
    content.sendType = reType;
    content.sendMsgId = reMsgId;
    content.sendContent = reContent;
    
    content.replyType = sendContent.msgType;
    content.replyContent = sendContent.modelToDto;
    if ([sendContent isKindOfClass:GCATMessageContent.class]) {
        GCATMessageContent *atContent = (GCATMessageContent *)sendContent;
        content.atId = atContent.memberId;
    }
    
    return content;
}

/// 构造礼物消息content
+ (instancetype)contentWithGiftModel:(GCGiftModel *)gift count:(int32_t)count rank:(int32_t)rank userId:(int64_t)userId comment:(NSString *)comment combo:(int32_t)combo {
    GCGiftMessageContent *content = [GCGiftMessageContent new];
    content.gift = gift.yy_modelToJSONObject;
    content.rank = rank;
    content.num = count;
    content.userId = userId;
    content.comment = comment;
    content.combo = combo;
    return content;
    
}

/// 构造红包消息content
+ (instancetype)contentWithRedPacketID:(int64_t)rId status:(GCRedPacketStatus)status coin:(int64_t)coin comment:(NSString *)comment {
    GCRedPacketMessageContent *content = [GCRedPacketMessageContent new];
    content.rId = rId;
    content.status = status;
    content.coin = coin;
    content.attach = comment;
    return content;
}

/// 构造问答消息content
+ (instancetype)contentWithQA:(NSString *)question isQuestion:(BOOL)isQuestion answers:(NSArray *)answers answersIndex:(int32_t)answersIndex {
    GCQuestionAnswerMessageContent *content = [GCQuestionAnswerMessageContent new];
    content.isQuestion = isQuestion;
    content.desc = question;
    content.answers = answers;
    content.answerIndex = answersIndex;
    return content;
}

@end


#pragma mark - 🌺🌺文本消息
@implementation GCTextMessageContent

/// 消息类型
- (GCMessageType)msgType {
    return GCMessageType_Text;
}

- (NSString *)modelToDto {
    return @{
        @"text" : NoneNullString(self.text),
        @"top" : @(self.top),
    }.yy_modelToJSONString;
}

@end


#pragma mark - 🌺🌺语音消息
@implementation GCVoiceMessageContent

/// 消息类型
- (GCMessageType)msgType {
    return GCMessageType_Voice;
}


- (NSString *)modelToDto {
    return @{
        @"url" : NoneNullString(self.remoteUrl),
        @"duration" : @(self.duration),
    }.dictionaryToJsonString;
}

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"remoteUrl" : @"url",
    };
}


@end


#pragma mark - 🌺🌺图片消息
@implementation GCImageMessageContent

/// 消息类型
- (GCMessageType)msgType {
    return GCMessageType_Image;
}


+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"remoteUrl" : @"url",
        @"fileLength" : @"s",
        @"original" : @"o",
        @"width" : @"w",
        @"height" : @"h",
    };
}

- (NSString *)modelToDto {
    return @{
        @"url" : NoneNullString(self.remoteUrl),
        @"w" : @(self.width),
        @"h" : @(self.height),
        @"o" : [NSNumber numberWithBool:self.original],
        @"s" : @(self.fileLength),
    }.dictionaryToJsonString;
}


@end
#pragma mark - 🌺🌺fen图片消息
@implementation GCImagefenMessageContent

/// 消息类型
- (GCMessageType)msgType {
    return GCMessageType_Image_fen;
}


+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"remoteUrl" : @"url",
        @"fileLength" : @"s",
        @"original" : @"o",
        @"width" : @"w",
        @"height" : @"h",
    };
}

- (NSString *)modelToDto {
    return @{
        @"url" : NoneNullString(self.remoteUrl),
        @"w" : @(self.width),
        @"h" : @(self.height),
        @"o" : [NSNumber numberWithBool:self.original],
        @"s" : @(self.fileLength),
    }.dictionaryToJsonString;
}


@end

#pragma mark - 🌺🌺wish消息
@implementation GCWishMessageContent

@end

#pragma mark - 🌺🌺视频消息
@implementation GCVideoMessageContent

/// 消息类型
- (GCMessageType)msgType {
    return GCMessageType_Video;
}

- (NSString *)localCoverUrl {
    if (!_localCoverUrl && _coverRelativePath.length) {
        _localCoverUrl = [NSString stringWithFormat:@"%@%@", NSHomeDirectory(), self.coverRelativePath];
    }
    return _localCoverUrl;
}

- (NSString *)modelToDto {
    return @{
        @"url" : NoneNullString(self.remoteUrl),
        @"cover" : NoneNullString(self.remoteCoverUrl),
        @"w" : @(self.width),
        @"h" : @(self.height),
        @"s" : @(self.fileLength),
        @"duration" : @(self.duration),
    }.dictionaryToJsonString;
}

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"remoteUrl" : @"url",
        @"remoteCoverUrl" : @"cover",
        @"fileLength" : @"s",
        @"original" : @"o",
        @"width" : @"w",
        @"height" : @"h",
    };
}

@end


#pragma mark - 🌺🌺问答消息

@implementation GCQuestionAnswerMessageContent

/// 消息类型
- (GCMessageType)msgType {
    return GCMessageType_QuestionAnswer;
}

- (NSString *)answerString {
    NSArray *arrayAnswer = [NSArray yy_modelArrayWithClass:GCMsgQuestionAnswerModel.class json:self.answers];
    NSString *answerStr = @"";
    if (arrayAnswer.count > self.answerIndex) {
        GCMsgQuestionAnswerModel * model = arrayAnswer[self.answerIndex];
        answerStr = model.answer;
    }
    return answerStr;
}

@end


#pragma mark - 🌺🌺音视频消息

@implementation GCRtcMessageContent

+ (NSArray<NSString *> *)modelPropertyBlacklist {
    return @[@"displayCallTime", @"displayContent", @"displayConversationContent"];
}

/// 消息类型
- (GCMessageType)msgType {
    switch (self.callType) {
        case GCCallTypeAudio:
        case GCCallTypeAudioMatch:
            return GCMessageType_RtcAudio;
        case GCCallTypeAudioEnergy:
            return GCMessageType_AudioEnergy;
        case GCCallTypeVideoEnergy:
            return GCMessageType_VideoEnergy;
        default:
            return GCMessageType_RtcVideo;
    }
}

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"event" : @"type",
        @"roomId" : @"room",
    };
}
 
- (NSString *)contentId {
    return self.roomId;
}

- (BOOL)isCaller {
    return self.callerId == MWCache.user.userId;
}

- (NSString *)displayContent {
    if (!_displayContent) {
        switch (self.event) {
                
            case GCRtcEventFailed:
            case GCRtcEventCancel:
            case GCRtcEventNoResponse:
                _displayContent = self.isCaller ? @"已取消" : @"对方已取消";
                break;

            case GCRtcEventReject:
                _displayContent = self.isCaller ? @"对方已拒绝" : @"已拒绝";
                break;

            case GCRtcEventBusy:
//                _displayContent = self.isCaller ? @"对方忙线中" : @"忙线未接听";
                _displayContent = self.isCaller ? @"对方网络不佳，请稍后再试" : @"对方未接听";

                break;

            case GCRtcEventUnsupported:
                _displayContent = @"版本不支持";
                break;
                
            default:
                // serverTime 时间秒
                if (self.serverTime >0) {
                    int minute = (int)(self.serverTime/60);
                    int second = (int)(self.serverTime%60);
                    _displayContent = [NSString stringWithFormat:@"%02d:%02d", minute, second];
                    break;
                }
                
                if (self.callTime <= 0) {
                    if (self.time > 0) self.callTime = self.time * 1000;
                }
                if (self.callTime <= 0) {
                    _displayContent = self.isCallSuccess ? @"00:00" : @"通话结束";
                    break;
                }
                int minute = (int)(self.callTime/60000);
                int second = (int)((self.callTime/1000)%60);
                _displayContent = [NSString stringWithFormat:@"%02d:%02d", minute, second];
                break;
        }
    }
    return _displayContent;
}

/// 是否语音类型的通话
- (BOOL)isAudio {
    return self.callType == GCCallTypeAudio || self.callType == GCCallTypeAudioMatch || self.callType == GCCallTypeAudioEnergy;
}

/// 音视频会话列表的内容显示
- (NSString *)displayConversationContent {
    if (!_displayConversationContent) {
        NSString *entranceStr = (self.entrance == GCRtcEntranceInvitation && !self.isCaller) ? @"邀请" : @"";
        if (self.isAudio) {
            _displayConversationContent = [NSString stringWithFormat:@"%@语音通话 %@", entranceStr, self.displayContent];
        } else {
            _displayConversationContent = [NSString stringWithFormat:@"%@视频通话 %@", entranceStr, self.displayContent];
        }
    }
    return _displayConversationContent;
}

/// 是否成功接通通话
- (BOOL)isCallSuccess {
    return self.event == GCRtcEventHangup || self.event >= GCRtcEventArrearages;
}

/// 是否属于漏接类型
- (BOOL)isMissCall {
    return self.event == GCRtcEventBusy || self.event == GCRtcEventCancel || self.event == GCRtcEventNoResponse;
}


- (BOOL)showPointOrIntimacy
{

    if(MWCache.user.isFemale &&
       self.point.length >0 &&
       [self.point integerValue] >0){
        return  YES;
    }
    
    if(MWCache.user.isMale &&
       self.intimacy.length >0 &&
       [self.intimacy integerValue]>0){
        return  YES;
    }
    
    return NO;
    
}



- (NSMutableAttributedString *)attributeText
{
    if(!_attributeText){
        _attributeText = self.makeAttribute;
    }
    return _attributeText;
}


- (NSMutableAttributedString *)makeAttribute {
    
    if(![self showPointOrIntimacy]){
        
        return nil;
    }
    NSString *text1 = [self isAudio] ? @"本次语音通话增加 " : @"本次视频通话增加 ";
    NSString *text2 = nil;
    NSString *text3 = nil;
    if(MWCache.user.isFemale){
        text2 = self.point;
        text3 = @" 积分";
       
    }else{
        text2 = self.intimacy;
        text3 = @" 亲密度";
       
    }
    NSMutableAttributedString *atts = [AttributedStringCommon textAttributedString:text1 font:GCFont_Regular(12) textColor:UIColor.whiteColor scale:NO];
    

    NSMutableAttributedString* atts2 = [AttributedStringCommon textAttributedString:text2 font:GCFont_Regular(12) textColor:[UIColor colorWithHexString:@"#F44185"] scale:NO];
    
    NSMutableAttributedString* atts3 = [AttributedStringCommon textAttributedString:text3 font:GCFont_Regular(12) textColor:UIColor.whiteColor scale:NO];
    
    [atts appendAttributedString:atts2];
    [atts appendAttributedString:atts3];
    return atts;
    
}





@end

#pragma mark - 🌺🌺 音视频邀请消息
@implementation GCRtcInviteMessageContent

- (GCMessageType)msgType {
    return GCMessageType_RtcInvite;
}

@end


#pragma mark - 🌺🌺回复消息

@implementation GCReplyMessageContent

- (GCMessageType)msgType {
    return GCMessageType_Reply;
}


@end


#pragma mark - 🌺🌺礼物消息

@implementation GCGiftMessageContent

- (GCMessageType)msgType {
    return GCMessageType_Gift;
}

//- (NSString *)modelToDto {
//    return @{
//        @"comment" : NoneNullString(self.comment),
//        @"id" : @(self.giftId),
//        @"bagType" : @(self.bagType),
//        @"num" : @(self.num),
//        @"userId" : @(self.userId),
//        @"combo" : @(self.combo),
//
//    }.dictionaryToJsonString;
//}
+ (NSArray<NSString *> *)modelPropertyBlacklist {
    return @[@"receiver",@"inIdsUsers",@"giftModel"];
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"micUsers" : [GCGiftMicUser class]};
}

- (GCUserModel *)receiver {
    if (!_receiver && self.userId > 0) {
        _receiver = [GCDatabase getUserWithId:self.userId];
        if (!_receiver) {
            // 如果本地数据库也没有，则新建一个模型，然后发起请求，请求结束后通过 MWDS 进行自动更新
            _receiver = [GCUserModel new];
            _receiver.userId = self.userId;
            [[GCApi new] getUserInfoDetailWithUserId:_receiver.userId access:NO];
        }
    }
    return _receiver;
}

- (NSArray<GCUserModel *> *)inIdsUsers {
    if (!_inIdsUsers) {
        if (!self.ids.count) {
            _inIdsUsers = @[];
        } else {
            _inIdsUsers = [GCDatabase getUsersWithIds:self.ids];
            if (!_inIdsUsers) {
                _inIdsUsers = @[];
            }
        }
    }
    return _inIdsUsers;
}

- (GCGiftModel *)giftModel {
    if (!_giftModel && self.gift) {
        _giftModel = [GCGiftModel yy_modelWithJSON:self.gift];
    }
    return _giftModel;
}

@end


#pragma mark - 🌺🌺红包消息content

@implementation GCRedPacketMessageContent

- (GCMessageType)msgType {
    return GCMessageType_Redpacket;
}

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"rId" : @"id",};
}

@end


#pragma mark - 🌺🌺家族邀请消息content

@implementation GCFamilyInviteMessageContent

- (GCMessageType)msgType {
    return GCMessageType_FamilyInvite;
}

@end

#pragma mark - 🌺🌺赠送贵族消息content

@implementation GCPresentNobelMessageContent

- (GCMessageType)msgType {
    return GCMessageType_PresentNobel;
}

@end


#pragma mark - 🌺🌺动态转私信消息content

@implementation GCMomentMessageContent

- (GCMessageType)msgType {
    return GCMessageType_Moment;
}

@end


#pragma mark - 🌺🌺空投消息content

@implementation GCAirDropMessageContent

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"eventId" : @"id",
        @"airDropId" : @"airdropId"
    };
}

- (GCMessageType)msgType {
    return GCMessageType_AirDrop;
}

- (NSString *)contentId {
    return [NSString stringWithFormat:@"%lld", self.eventId];
}

/// 空投数据
- (GCAirdropItem *)item {
    if (!_item) {
        _item = [GCAirdropItem new];
    }
    return _item;
}

- (void)setEventId:(int64_t)eventId {
    if (_eventId != eventId) {
        [MWDataSync removeSyncObject:self];
        _eventId = eventId;
        [MWDataSync addSyncObject:self];
    }
}

/// 获取空投状态
- (GCAirDropStatus)getAirDropStatus {
    switch (_status) {
            // 已领取、已抢光、已过期状态，不会再发生改变，直接返回当前状态
        case GCAirDropStatusReceived:
        case GCAirDropStatusDone:
        case GCAirDropStatusExpired:
            return _status;

            // 其他状态，有可能发生变化，需要每次都根据判断条件来返回，但不修改_status的值
        default:
            // 已过期
            if (ServerTimestamp >= self.expireTime) return GCAirDropStatusExpired;
            // 其他条件无法判断，直接返回未领取
            return GCAirDropStatusUnreceived;
    }
}

/// 距离开始空投的剩余时间，毫秒
- (int64_t)remainingTimeStart {
    switch (self.getAirDropStatus) {
            // 已领取、已抢光、已过期状态，直接返回0
        case GCAirDropStatusReceived:
        case GCAirDropStatusDone:
        case GCAirDropStatusExpired:
            return 0;

            // 其他状态，根据开始时间做判断
        default:
            int64_t remainingTime = self.startTime - ServerTimestamp;
            return remainingTime > 0 ? remainingTime : 0;
    }
}


@end


#pragma mark - 🌺🌺 @消息content
@implementation GCATMessageContent

- (GCMessageType)msgType {
    return GCMessageType_At;
}

@end


#pragma mark - 🌺🌺 游戏消息 - 骰子
@implementation GCDiceMessageContent

- (GCMessageType)msgType {
    return GCMessageType_Dice;
}

@end


#pragma mark - 🌺🌺 游戏消息 - 猜拳
@implementation GCFingerGuesssingMessageContent

- (GCMessageType)msgType {
    return GCMessageType_FingerGuessing;
}

@end


#pragma mark - 🌺🌺语聊房邀请消息content

@implementation GCAudioRoomInviteMessageContent

- (GCMessageType)msgType {
    switch (self.mode) {
        case GCRoomModeFamily: return GCMessageType_InviteFriendJoinRoom;
        default: return GCMessageType_InviteFriendJoinPlayRoom;
    }
}

@end


#pragma mark - 🌺🌺 活动助手消息
@implementation GCAssistantMessageContent

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"rId" : @"id",
    };
}

- (GCMessageType)msgType {
    return GCMessageType_Assistant;
}

- (NSString *)contentId {
    return @(self.rId).stringValue;
}

//- (void)setTitle:(NSString *)title {
//    if (title.length > 8 && MWCache.user.nickname.length) {
//        title = [title stringByReplacingOccurrencesOfString:@"[nickname]" withString:MWCache.user.nickname];
//    }
//    _title = title;
//}

- (NSString *)title {
    if ([_title containsString:@"[nickname]"]) {
        if (MWCache.user.nickname.length) {
            _title = [_title stringByReplacingOccurrencesOfString:@"[nickname]" withString:MWCache.user.nickname];
        }
    }
    return _title;
}

@end


#pragma mark - 🌺🌺在线通告通知Content

@implementation GCSystemOnlineNoticeMessageContent

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"targetId" : @"id"};
}

@end

#pragma mark -- 滚动聊天信息

@implementation GCUserRollChatModel

//+ (NSDictionary *)modelCustomPropertyMapper {
//    return @{@"nobleId" : @"id",};
//}




+ (nullable NSDictionary<NSString *, id> *)modelContainerPropertyGenericClass {
    return @{
        @"list" :[GCUserRollChatItem class],
    };
}



@end



// 匹配消息
@implementation GCMatchMessageContent



@end

@implementation GCRtcCallTimeMessageContent


@end

//
//  GCMessage+Logic.m
//  GCPublic
//
//  Created by alfie on 2022/4/20.
//

#import "GCMessage+Logic.h"
#import "GCRoomMessageContent.h"
#import "GCRoomModuleService.h"
#import "GCGiftModel.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataBase.h>
#import "SDImageCache.h"
#import "MWCache+MemoryAndDisk.h"
#import "QX9_GCPlistInfo_MY7.h"

@implementation TCYGCMessage (Logic)

#pragma mark - 消息初始化配置
- (void)_init {
    // 配置房间消息
    if (self.conversationType == GCConversationTypeAudioRoom || self.conversationType == GCConversationTypePlayAudioRoom) {
        [self _initRoomMsg];
        return;
    }
    // 配置其他消息
    _isSender = (self.fromId == MWCache.user.userId);
    _shouldSaveToDatabase = YES;
    if (self.sender.isOfficeAccount) _isRead = NO;
    switch (self.msgType) {
            
            // 亲密度变化通知，不展示角标，不展示UI，不存数据库
        case GCMessageType_ReceivedIntimacyUpdate:
        case GCMessageType_System10002:
            self.isRead = YES;
            _shouldSaveToDatabase = NO;
            break;
            
            // 系统通知消息，不展示角标，不展示UI
            
        case GCMessageType_System10003:
        {
            self.isRead = YES;
            _shouldSaveToDatabase = NO;
            GCSystemMessageContent *content = self.content;
            NSString *cccc = content.payload[@"content"];
            dispatch_async(dispatch_get_main_queue(), ^{
                MWToast.showMsg(cccc);
            });
        }
            return;;
            
        case GCMessageType_System10000:
        case GCMessageType_ReceivedBlackListOperation:
        case GCMessageType_ReceivedRecallMessage:
        case GCMessageType_ReceivedMessageRead:
        case GCMessageType_MomentNotify:
        case GCMessageType_RtcNotify:
            self.isRead = YES;
            break;
            
            // 谁看过我
        case GCMessageType_MineLookMe:
            self.isRead = YES;
            _latestMsgEnable = YES;
            self.conversationId = GCConversationId_Visitor;
            self.conversationType = GCConversationTypeChat;
            break;
            

            // 系统提示消息
        case GCMessageType_System:
        case GCMessageType_System10001:
            if (/*self.contentType == GCSystemContentType_HeartBeat ||*/
                self.contentType == GCSystemContentType_Cupid) {
                // 心动消息，展示UI
                self.displayMsgEnable = self.latestMsgEnable = YES;
            } else if (self.contentType == GCSystemContentType_Recall) {
                // 撤回消息，展示UI
                self.isRead = YES;
                self.displayMsgEnable = self.latestMsgEnable = YES;
            }else if(self.contentType == GCSystemContentType_Service && self.fromId >0){
                // 主要是 邀请设置微信联系方式消息
                self.displayMsgEnable = self.latestMsgEnable = YES;
            }else {
                // 其他消息，只展示在聊天页面的UI，不展示在会话
                self.isRead = YES;
                self.displayMsgEnable = YES;
            }
            break;
            
            // 小助手系统消息，展示UI，展示角标
        case GCMessageType_System1000: {
            // 封禁消息只有半封禁才需要展示
//            if (self.contentType == GCSystemContentType_AccountBanned) {
//                GCSystemMessageContent *content = self.content;
//                GCAccountStatus status = (GCAccountStatus)([[content.payload valueForKey:@"status"] longLongValue]);
//                if (status != GCAccountStatusActivePartBan) break;
//            }
            self.displayMsgEnable = self.latestMsgEnable = YES;
            if (!self.isSender) self.badge = 1;
        }
            break;

        case GCMessageType_ReceivedGroupCreated :
        case GCMessageType_ReceivedGroupMemberAdd :
        case GCMessageType_ReceivedGroupMemberRem :
        case GCMessageType_ReceivedGroupDissovle :
        case GCMessageType_ReceivedGroupOwnerChange:
        case GCMessageType_ReceivedGroupMemberExit :
        case GCMessageType_ReceivedGroupMemberJoin :
        case GCMessageType_ReceivedGroupTouristsJoin :
        case GCMessageType_ReceivedGroupTouristsExit :
        case GCMessageType_AudioMatch:
        case GCMessageType_VideoMatch:
        case GCMessageType_NewMatchMsg:
        case GCMessageType_TerminaMatchMsg:{
            _shouldSaveToDatabase = NO;
            self.displayMsgEnable = NO;
        }
            break;
        
            // 音视频消息，只有结束消息才需要展示和存数据库
        case GCMessageType_RtcAudio:
        case GCMessageType_RtcVideo:
        case GCMessageType_AudioEnergy:
        case GCMessageType_VideoEnergy:{
            GCRtcMessageContent *content = self.content;
            if (content.event < GCRtcEventHangup) {
                _shouldSaveToDatabase = NO;
                self.displayMsgEnable = self.latestMsgEnable = NO;
                break;
            }
            self.displayMsgEnable = self.latestMsgEnable = YES;
            // 漏接电话需要记录角标
            if (!content.isCaller && content.isMissCall) self.badge = 1;
        }
            break;
            
            // 礼物、红包消息
        case GCMessageType_Gift:
        case GCMessageType_Redpacket: {
            if (self.isSender) {
                self.badge = 0;
//                self.isRead = YES;
            }
            self.displayMsgEnable = self.latestMsgEnable = YES;
            if (!self.isSender) self.badge = 1;

        }
            break;

            // 其他消息添加角标
        default:
            self.displayMsgEnable = self.latestMsgEnable = YES;
            if (!self.isSender) self.badge = 1;
            break;
    }

    if (!self.isRead && self.isSender) {
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedMessageReadNotification:) name:GCNotification_DidReceivedReadMessage object:nil];
    }
}


/// 配置房间消息
- (void)_initRoomMsg {
    _isSender = (self.fromId == MWCache.user.userId);
    _shouldSaveToDatabase = YES;
    _isRead = YES;
    switch (self.msgType) {
            // 文本消息、礼物消息
        case GCMessageType_Text:
        case GCMessageType_Gift: {
            self.style.room_showUserInfo = _displayMsgEnable = YES;
        }
            break;
            
        default: {
            switch (self.contentType) {
                    // 加入房间、分享房间
                case GCSystemContentType_Room_Joined:
                case GCSystemContentType_Room_Share:
                    self.style.room_showUserInfo = _displayMsgEnable = YES;
                    break;
                    
                    // 房间信息变化
                case GCSystemContentType_Room_InfoUpdate: {
                    GCRoomMessageContent *content = self.content;
                    // 非公告消息，不展示UI
                    if (content.infoType == GCRoomInfoTypeAnnouncement) {
                        _displayMsgEnable = YES;
                    }
                }
                    break;

                    // 官方提示消息，展示UI，不展示用户信息
                case GCSystemContentType_Room_SystemTip: {
                    self.style.room_showUserInfo = NO;
                }
                    break;
                    
                case GCSystemContentType_Room_OnMic:
                case GCSystemContentType_Room_OffMic: {
                    GCRoomMessageContent *content = self.content;
                    if (content.micId == GCId_HostMic) {
                        self.style.room_showUserInfo = _displayMsgEnable = NO;
                    } else {
                        self.style.room_showUserInfo = _displayMsgEnable = YES;
                    }
                }
                    break;
                case GCSystemContentType_Room_TV: {
                    self.style.room_showUserInfo = NO;
                    _displayMsgEnable = YES;
                }
                    break;
                case GCSystemContentType_Room_OnMicRequest:
                case GCSystemContentType_Room_OnMicRequestOperation:
                case GCSystemContentType_Room_Offline:
                case GCSystemContentType_Room_Online:
                case GCSystemContentType_Room_Leave:
                case GCSystemContentType_Room_BackMic:
                case GCSystemContentType_Room_SuspendedLeaveMic:
                case GCSystemContentType_Room_RemoveMember:
                case GCSystemContentType_Room_OwnerChange:
                case GCSystemContentType_Room_MicMute:
                case GCSystemContentType_Room_MicUnmute:
                case GCSystemContentType_Room_MicLock:
                case GCSystemContentType_Room_MicUnlock:
                case GCSystemContentType_Room_OnMicInvitation:
                case GCSystemContentType_Room_MicSwitch:
                case GCSystemContentType_Room_TopThree:
                case GCSystemContentType_Room_HotUpdate:
                case GCSystemContentType_Room_HotClear:
                case GCSystemContentType_Room_UnmatchedAnimation:
                case GCSystemContentType_AuctionRoom_Bid:
                case GCSystemContentType_AuctionRoom_progressChange:
                case GCSystemContentType_MatchMakingRoom_progressChange:
                case GCSystemContentType_Room_RejectBeGuest:
                case GCSystemContentType_Room_Close:
                case GCSystemContentType_Room_AddManager:
                case GCSystemContentType_Room_RemManager:
                case GCSystemContentType_MatchMakingRoom_selectUser:{
                    _displayMsgEnable = NO;
                }
                    break;
                    
                    // 其他消息及无法识别的消息，展示UI，不展示用户信息
                default:
                    _displayMsgEnable = YES;
                    break;
            }
        }
            break;
    }
}


#pragma mark - 房间消息富文本
/// 构造房间消息的富文本
- (NSMutableAttributedString *)makeRoomAttributeString {
    // 根据消息类型，拼接消息内容
    switch (self.msgType) {
            // 文本消息
        case GCMessageType_Text: {
            NSMutableAttributedString *attributeString = self.head_attributeString;
            GCTextMessageContent *content = self.content;
            [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:content.text ?: @"" attributes:@{NSForegroundColorAttributeName : [UIColor.whiteColor colorWithAlphaComponent:0.9]}]];
            return attributeString;
        }
            // 礼物消息
        case GCMessageType_Gift: {
            return self.makeGiftAttributeString;
        }
            
            // 其他消息，判断contentType
        default: {
            switch (self.contentType) {
                    // 官方提示消息
                case GCSystemContentType_Room_SystemTip: {
                    GCRoomMessageContent *content = self.content;
                    return [[NSMutableAttributedString alloc] initWithString:content.text ?: @"" attributes:@{NSForegroundColorAttributeName : [UIColor.whiteColor colorWithAlphaComponent:0.4]}];
                }
                    // 房间信息变更消息
                case GCSystemContentType_Room_InfoUpdate: {
                    GCRoomMessageContent *content = self.content;
                    // 公告消息类型
                    if (content.infoType == GCRoomInfoTypeAnnouncement) {
                        NSString *text = content.infoValue ?: @"";
//                        text = [text stringByReplacingOccurrencesOfString:@"\uFFFC" withString:@""];
                        return [[NSMutableAttributedString alloc] initWithString:text attributes:@{NSForegroundColorAttributeName : GCColor_Yellow}];
                    }
                }
                    break;
                    // 有人加入房间
                case GCSystemContentType_Room_Joined: {
                    GCRoomMessageContent *content = self.content;
                    NSMutableAttributedString *attributeString = self.head_attributeString;
                    
                    [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:@"进入了房间 " attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}]];
                    [attributeString appendAttributedString:self.ext.gender == GCGenderTypeMale ? self.welcomeHim_attributeString : self.welcomeHer_attributeString];
                    // 添加点击事件
                    YYTextHighlight *textHighlight = YYTextHighlight.new;
                    textHighlight.tapAction = ^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
                        if (content.tapAction) content.tapAction(GCRoomMessageAttributeTypeWelcome);
                    };
                    [attributeString yy_setTextHighlight:textHighlight range:NSMakeRange(attributeString.length - 1, 1)];
                    return attributeString;
                }
                    break;
                    // 房间分享
                case GCSystemContentType_Room_Share: {
                    GCRoomMessageContent *content = self.content;
                    NSString *roomModeStr = @"家族互动厅";
                    switch (content.mode) {
                        case GCRoomModeAuction:
                            roomModeStr = @"关系拍拍房";
                            break;
                        case GCRoomModeMatchMaking:
                            roomModeStr = @"心动交友房";
                            break;
                        default:
                            break;
                    }
                    NSMutableAttributedString *attributeString = self.head_attributeString;
                    [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"分享了%@ ",roomModeStr] attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}]];
                    [attributeString appendAttributedString:self.share_attributeString];
                    // 添加点击事件
                    YYTextHighlight *textHighlight = YYTextHighlight.new;
                    textHighlight.tapAction = ^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
                        if (content.tapAction) content.tapAction(GCRoomMessageAttributeTypeShare);
                    };
                    [attributeString yy_setTextHighlight:textHighlight range:NSMakeRange(attributeString.length - 1, 1)];
                    return attributeString;
                }
                    break;
                case GCSystemContentType_Room_OnMic:
                case GCSystemContentType_Room_OffMic: {
                    NSMutableAttributedString *attributeString = self.head_attributeString;
                    GCRoomMessageContent *content = self.content;
                    ///还需判断房间?
                    NSString *display = self.contentType == GCSystemContentType_Room_OffMic ? @"已下麦" : @"已上麦";
                    if (content.micId == -2) {
                        display = self.contentType == GCSystemContentType_Room_OffMic ? @"已下嘉宾位" : @"已上嘉宾位";
                    }
                    [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:display attributes:@{NSForegroundColorAttributeName : [UIColor.whiteColor colorWithAlphaComponent:0.9]}]];
                    return attributeString;
                }
                    break;
                    
                case GCSystemContentType_Room_TV: {
                    return self.makeTVAttributeString;
                }
                    break;
                default:
                    break;
            }
        }
            break;
    }
    // 无法识别的消息
    return [[NSMutableAttributedString alloc] initWithString:GCKey_UnsupportMsg attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}];
}

/// 构造礼物消息富文本
- (NSMutableAttributedString *)makeGiftAttributeString {
    NSMutableAttributedString *attributeString = self.head_attributeString;
    [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:@"送了" attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}]];
    GCGiftMessageContent *content = self.content;
    if (content.micUsers.count <= 1) {
        GCGiftMicUser *micUser = content.micUsers[0];
        if (micUser.pos > 0) {//几麦
            [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%d麦 ", micUser.pos] attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}]];
        }
    }
    NSInteger idx = content.micUsers.count;
    for (GCGiftMicUser *micUser in content.micUsers) {
        idx --;
        if (micUser.nickname.length) {
            [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@", micUser.nickname] attributes:@{NSForegroundColorAttributeName : micUser.nobleId >= 1 ? GCColor_Red : GCColorFromStringA(@"#FFFFFF", .4)}]];
            YYTextHighlight *textHighlight = YYTextHighlight.new;
            textHighlight.tapAction = ^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
                if (content.didSelectedUser) content.didSelectedUser(micUser.userId);
            };
            [attributeString yy_setTextHighlight:textHighlight range:NSMakeRange(attributeString.length - micUser.nickname.length, micUser.nickname.length)];
            if (idx > 0) {
                [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:@"、" attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}]];
            }
        }
    }

    [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@" %d个 %@", content.num, content.giftModel.name] attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}]];
    UIImage *image = [SDImageCache.sharedImageCache imageFromCacheForKey:content.giftModel.staticSrc];
    if (!image && content.giftModel.staticSrc.length) {
        WeakSelf(self);
        [[SDWebImageDownloader sharedDownloader] downloadImageWithURL:[NSURL URLWithString:content.giftModel.staticSrc] completed:^(UIImage * _Nullable image, NSData * _Nullable data, NSError * _Nullable error, BOOL finished) {
            if (!error) {
                [[SDImageCache sharedImageCache] storeImageDataToDisk:data forKey:content.giftModel.staticSrc];
                // 替换图片
                [attributeString replaceCharactersInRange:NSMakeRange(attributeString.length - 1, 1) withAttributedString:[weakself gift_attributeString:image]];
                // KVO触发刷新
                weakself.displayRoomContent = attributeString;
            }
        }];
    }
    [attributeString appendAttributedString:[self gift_attributeString:image]];
    return attributeString;
}

/// 获取消息头部的富文本（用户装扮+用户昵称）
- (NSMutableAttributedString *)head_attributeString {
    NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
    // 设置富文本首行缩进，roomUser_W：用户昵称之前的各种装扮等级拼接视图的宽度
    style.firstLineHeadIndent = self.style.roomUser_W;
    style.lineSpacing = 3;
    // 拼接用户昵称
    NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@ ", self.ext.nickname] attributes:@{NSParagraphStyleAttributeName : style, NSForegroundColorAttributeName : (self.ext.nobleLevel >= 1 ? GCColor_Red : GCColorFromStringA(@"#FFFFFF", .4))}];
    return attributeString;
}

/// 获取我也要分享的富文本
- (NSAttributedString *)share_attributeString {
    static NSAttributedString *attributeString;
    if (!attributeString) {
        UIImage *image = [GCRoomModuleService imageNamed:@"room_message_share"];
        attributeString = [NSAttributedString yy_attachmentStringWithContent:image contentMode:(UIViewContentModeScaleAspectFit) attachmentSize:(CGSizeMake(67, 16)) alignToFont:GCFont_Regular(13) alignment:(YYTextVerticalAlignmentCenter)];
//        NSTextAttachment *attachment = NSTextAttachment.new;
//        attachment.image = image;
//        attachment.bounds = CGRectMake(0, -4, 67, 16);
//        attributeString = [NSAttributedString attributedStringWithAttachment:attachment];
    }
    return attributeString;
}

/// 获取欢迎她的富文本
- (NSAttributedString *)welcomeHer_attributeString {
    static NSAttributedString *attributeString;
    if (!attributeString) {
        UIImage *image = [GCRoomModuleService imageNamed:@"room_message_joined_welcomeHer"];
        attributeString = [NSAttributedString yy_attachmentStringWithContent:image contentMode:(UIViewContentModeScaleAspectFit) attachmentSize:(CGSizeMake(58, 16)) alignToFont:GCFont_Regular(13) alignment:(YYTextVerticalAlignmentCenter)];
//        NSTextAttachment *attachment = NSTextAttachment.new;
//        attachment.image = image;
//        attachment.bounds = CGRectMake(0, -4, 58, 16);
//        attributeString = [NSAttributedString attributedStringWithAttachment:attachment];
    }
    return attributeString;
}

/// 获取欢迎他的富文本
- (NSAttributedString *)welcomeHim_attributeString {
    static NSAttributedString *attributeString;
    if (!attributeString) {
        UIImage *image = [GCRoomModuleService imageNamed:@"room_message_joined_welcomeHim"];
        attributeString = [NSAttributedString yy_attachmentStringWithContent:image contentMode:(UIViewContentModeScaleAspectFit) attachmentSize:(CGSizeMake(58, 16)) alignToFont:GCFont_Regular(13) alignment:(YYTextVerticalAlignmentCenter)];
//        NSTextAttachment *attachment = NSTextAttachment.new;
//        attachment.image = image;
//        attachment.bounds = CGRectMake(0, -4, 58, 16);
//        attributeString = [NSAttributedString attributedStringWithAttachment:attachment];
    }
    return attributeString;
}

/// 获取礼物占位图的富文本
- (NSAttributedString *)gift_attributeString:(UIImage *)giftImage {
    if (!giftImage) {
        // 礼物图片如果未加载成功，先使用占位图，下载完成后再刷新
        static NSAttributedString *attributeString;
        UIImage *image = [UIImage imageWithColor:[UIColor.whiteColor colorWithAlphaComponent:0.4]];
        attributeString = [NSAttributedString yy_attachmentStringWithContent:image contentMode:(UIViewContentModeScaleAspectFit) attachmentSize:(CGSizeMake(14, 14)) alignToFont:GCFont_Regular(13) alignment:(YYTextVerticalAlignmentCenter)];
        return attributeString;
    }
    // 存在礼物图片，则动态加载
    NSAttributedString *attributeString = [NSAttributedString yy_attachmentStringWithContent:giftImage contentMode:(UIViewContentModeScaleAspectFit) attachmentSize:(CGSizeMake(14, 14)) alignToFont:GCFont_Regular(13) alignment:(YYTextVerticalAlignmentCenter)];
//        NSTextAttachment *attachment = NSTextAttachment.new;
//        attachment.image = giftImage;
//        attachment.bounds = CGRectMake(0, -3, 14, 14);
//        attributeString = [NSAttributedString attributedStringWithAttachment:attachment];
    return attributeString;
}


- (NSMutableAttributedString *)makeTVAttributeString {
    GCTVMessageContent *content = self.content;
    
    NSAttributedString *userNameAtt = [[NSAttributedString alloc] initWithString:content.userNickname.length ? content.userNickname : @"" attributes:@{NSForegroundColorAttributeName : content.userNobleLevel >= 1 ? GCColor_Red : GCColorFromStringA(@"#FFFFFF", .4), NSFontAttributeName: GCFont_Regular(13)}];
    
    NSAttributedString *targetNameAtt = [[NSAttributedString alloc] initWithString:content.targetNickname.length ? content.targetNickname :@"" attributes:@{NSForegroundColorAttributeName : content.targetNobleLevel >= 1 ? GCColor_Red : GCColorFromStringA(@"#FFFFFF", .4), NSFontAttributeName: GCFont_Regular(13)}];
    
    NSAttributedString *roomNameAtt = [[NSAttributedString alloc] initWithString:content.roomName.length ? content.roomName: @"" attributes:@{NSForegroundColorAttributeName : GCColorFromStringA(@"#FFFFFF", 1), NSFontAttributeName: GCFont_Regular(13)}];
    

    NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[[NSAttributedString alloc] initWithString:@"" attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}]];
    switch (content.tvType) {
        case GCTVMessageType_GiveGift:{
            [attributeString appendAttributedString:userNameAtt];
            [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:@"在[聊天室]" attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}]];
            [attributeString appendAttributedString:roomNameAtt];
            [attributeString yy_appendString:@"送了"];
            [attributeString appendAttributedString:targetNameAtt];
            [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@" %d个 %@", content.num, content.giftName] attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}]];
            NSString *strLast = [NSString stringWithFormat:@"，价值%lld金币，恭喜登上%@头条，引起所有人的注意！",content.giftCoin/100,kAppName];
            UIImage *image = [SDImageCache.sharedImageCache imageFromCacheForKey:content.gift.staticSrc];
            if (!image && content.gift.staticSrc.length) {
                WeakSelf(self);
                [[SDWebImageDownloader sharedDownloader] downloadImageWithURL:[NSURL URLWithString:content.gift.staticSrc] completed:^(UIImage * _Nullable image, NSData * _Nullable data, NSError * _Nullable error, BOOL finished) {
                    GCLog(@"-----语聊房 消息加载礼物 %d",image?1:0);
                    if (!error) {
                        [[SDImageCache sharedImageCache] storeImageDataToDisk:data forKey:content.gift.staticSrc];
                        NSInteger idx = attributeString.length - strLast.length-1;
                        if (attributeString.length > idx) {
                            // 替换图片
                            [attributeString replaceCharactersInRange:NSMakeRange(idx, 1) withAttributedString:[weakself gift_attributeString:image]];
                        }
                        // KVO触发刷新
                        weakself.displayRoomContent = attributeString;
                    }
                }];
            }
            [attributeString appendAttributedString:[self gift_attributeString:image]];
            [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:strLast attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}]];
            return attributeString;

        }
            break;
        case GCTVMessageType_Auction: {
            /*
             {昵称昵称} 在[聊天室] {名称名称} 花费{n}个{礼物名}拍下了{昵称昵称}的{拍卖物}{天数}天，恭喜登上app头条，引起所有人的注意！
             */
            
            [attributeString appendAttributedString:userNameAtt];
            [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:@"在[聊天室]" attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}]];
            [attributeString appendAttributedString:roomNameAtt];
            [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"花费%d个%@", content.num, content.giftName] attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}]];
           
            NSAttributedString *payStr = [[NSAttributedString alloc] initWithString:@"拍下了" attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}];
            
            NSString *strLast = [NSString stringWithFormat:@"的%@%d天，恭喜登上%@头条，引起所有人的注意！", content.detail, content.day,kAppName];
            
            UIImage *image = [SDImageCache.sharedImageCache imageFromCacheForKey:content.gift.staticSrc];
            if (!image && content.gift.staticSrc.length) {
                WeakSelf(self);
                [[SDWebImageDownloader sharedDownloader] downloadImageWithURL:[NSURL URLWithString:content.gift.staticSrc] completed:^(UIImage * _Nullable image, NSData * _Nullable data, NSError * _Nullable error, BOOL finished) {
                    GCLog(@"-----语聊房 消息加载礼物 %d",image?1:0);
                    if (!error) {
                        [[SDImageCache sharedImageCache] storeImageDataToDisk:data forKey:content.gift.staticSrc];
                        NSInteger idx = attributeString.length - targetNameAtt.length - payStr.length - strLast.length-1;
                        if (attributeString.length > idx) {
                            // 替换图片
                            [attributeString replaceCharactersInRange:NSMakeRange(idx, 1) withAttributedString:[weakself gift_attributeString:image]];
                        }
                        // KVO触发刷新
                        weakself.displayRoomContent = attributeString;
                    }
                }];
            }
            [attributeString appendAttributedString:[self gift_attributeString:image]];
            [attributeString appendAttributedString:payStr];
            [attributeString appendAttributedString:targetNameAtt];
            [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:strLast attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}]];
            return attributeString;
        }
            break;
        case GCTVMessageType_MatchMaking: {
            /*
             {昵称昵称} 与 {昵称昵称} 在[聊天室] {名称名称}达成了{心动旅行名}，恭喜登上app头条，引起所有人的注意！
             */
            
            [attributeString appendAttributedString:userNameAtt];
            [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:@"与" attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}]];
            [attributeString appendAttributedString:targetNameAtt];
            [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:@"在[聊天室]" attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}]];
            [attributeString appendAttributedString:roomNameAtt];
            [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"达成了%@，恭喜登上%@头条，引起所有人的注意！", content.detail,kAppName] attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}]];
            return attributeString;
        }
            break;
        default:
            break;
    }
    return [[NSMutableAttributedString alloc] initWithString:GCKey_UnsupportMsg attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor}];
}


#pragma mark - 金币消息过期监听
/// 监听金币消息的过期事件
- (void)observePointExpiredIfNeeded {
    // 不展示积分
    if (!self.style.showBottom || !MWCache.userSetting.common.showPoint) return;
    // 未回复状态
    if (!self.realPoint) {
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(updatePointExpired) name:GCNotification_NeedsUpdatePointExpiredStatus object:nil];
    }
}
//20000, ///阅后即焚已读
- (void)observeExpiredIfNeeded {
    // 不展示积分
//    GCImagefenMessageContent *content = self.content;
//    if (content.remoteUrl.length <= 0) return;
    // 未过期
//    if (self.msgType == GCMessageType_Image_fen) {
//        GCImagefenMessageContent *content = self.content;
//        if (content.remoteUrl.length>0) {
//            [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(fenLookUpdateExpired:) name:GCNotification_NeedsUpdateExpiredStatus object:nil];
//        }
//    }
}


/// 更新过期状态
- (void)updatePointExpired {
    // 已过期
    GCLog(@"pointExpireTime:%@",@(self.pointExpireTime));
    GCLog(@"expireTime:%@",@(self.expireTime));
    GCLog(@"ServerTimestamp:%@",@(ServerTimestamp));
    GCLog(@"realPoint:%@",self.realPoint);
    if (ServerTimestamp > self.pointExpireTime) {
        if (!self.realPoint) {
            self.realPoint = @"0";
        }
        [NSNotificationCenter.defaultCenter removeObserver:self name:GCNotification_NeedsUpdatePointExpiredStatus object:nil];
    }
}
/// 更新过期状态
- (void)fenLookUpdateExpired:(NSNotification *)notification{
    GCMessage *msg = notification.object;
    if (self.msgType == GCMessageType_Image_fen) {
        if (msg.content.msgId == self.msgId) {
            
            GCImagefenMessageContent *fen = msg.content;
            
            fen.remoteUrl = @"";
            
            [GCDatabase updateMessage:msg property:@"expireTime"];
            dispatch_async(dispatch_get_main_queue(), ^{
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_MessagereloadTableView object:self];
            });
            [NSNotificationCenter.defaultCenter removeObserver:self name:GCNotification_NeedsUpdateExpiredStatus object:nil];
            
            
        }
    }
    
}

@end

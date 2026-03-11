//
//  GCMessageStyle.m
//  GCPublic
//
//  Created by alfie on 2022/1/26.
//

#import "TCYGCMessageStyle.h"
#import "GCMessage.h"
#import <GCPublic/GCPublic.h>

@interface TCYGCMessageStyle ()

/** 消息 */
@property (nonatomic, weak) GCMessage *msg;

@end

@implementation TCYGCMessageStyle

static CGFloat Min_Cell_H = 42.0; /// 最小聊天Cell高度
static CGFloat Min_RoomCell_H = 40.0; /// 最小语聊房Cell高度
static CGFloat Min_RoomContent_W = 56.0; /// 最小语聊房内容宽度

/// 构造方法
+ (instancetype)styleWithMsg:(GCMessage *)msg {
    GCMessageStyle *style = GCMessageStyle.new;
    style.msg = msg;
    style.image_size = CGSizeMake(96, 134);
    style.video_size = CGSizeMake(96, 134);
    return style;
}

+ (NSArray<NSString *> *)modelPropertyBlacklist {
    return @[@"msg"];
}

#pragma mark - Getter
/// 是否展示底部
- (BOOL)showBottom {
    return (!self.msg.isSender && self.msg.pointNum2.floatValue > 0); 
}

/// 时间文本的高度
+ (CGFloat)time_H {
    return 25.0;
}

/// Cell之间的距离
+ (CGFloat)cell_space_H {
    return 20.0;
}

/// 昵称高度
- (CGFloat)nickName_H {
    if (self.msg.conversationType == GCConversationTypeGroupChat && self.msg.msgType != GCMessageType_System) {
        return 33.0;
    }
    return 0.0;
}

/// 内容宽度
- (CGFloat)content_W {
    if (_content_W <= 0) {
        if (_msg.conversationType == GCConversationTypeAudioRoom ||
            _msg.conversationType == GCConversationTypePlayAudioRoom) {
            [self roomCell_H];
        } else {
            [self cell_H];
        }
    }
    return _content_W;
}

/// 语聊房文本字体
+ (UIFont *)room_font {
    return GCFont_Regular(13);
}

/// 语聊用户信息宽度
- (CGFloat)roomUser_W {
    // 存在用户信息才计算
    if (_roomUser_W == 0 && _msg.ext.nickname.length) {
        // 初始头像宽度
        _roomUser_W += 17;
        // 财富魅力等级
        int64_t level = (_msg.ext.gender == GCGenderTypeMale) ? _msg.ext.wealthLevel : _msg.ext.charmLevel;
        if (level > 0) {
            _roomUser_W += (level > 9 ? 30 : 25);
        }
        // 贵族等级
        if (_msg.ext.nobleLevel > 0) {
            _roomUser_W += 18;
        }
        if (_msg.conversationType == GCConversationTypeAudioRoom) {
            // 家族语聊房 - 家族角色标识
            if (_msg.ext.familyRole >= GCFamilyMemberRoleTypeNormal) {
                _roomUser_W += 14;
            }
        } else {
            // 娱乐语聊房 - 房间角色标识
            if (_msg.ext.roomRole == GCRoomRoleAdmin || _msg.ext.roomRole == GCRoomRoleOwner) {
                _roomUser_W += 20;
            }
            
            ///有家族
            if (_msg.ext.familyName.length) {
               CGSize familyNameSize = [_msg.ext.familyName sizeThatFits:CGSizeMake(Screen_W - GCScaleFloat(95) - 35 - _roomUser_W - 6, 20) font:GCFont_Regular(9) lineBreakMode:NSLineBreakByWordWrapping];
                _roomUser_W += MAX(ceil(familyNameSize.width) + 6, 29 + 2);
                if (_msg.ext.familyRole > GCFamilyMemberRoleTypeNormal) {
                    switch (_msg.ext.familyRole) {
                        case GCFamilyMemberRoleTypeDeputyLeader:
                            _roomUser_W += 27+2;
                            break;
                        case GCFamilyMemberRoleTypeLeader:
                        case GCFamilyMemberRoleTypeElder:
                            _roomUser_W += 21+2;
                            break;
                        default:
                            break;
                    }
                }
            }
        }
    }
    return _roomUser_W;
}


#pragma mark - 返回Cell类名
- (NSString *)cellClassName {

    if (!_cellClassName) {
        _cellClassName = @"GCMessageTableViewCell";
        switch (_msg.msgType) {
                // 纯文本消息
            case GCMessageType_Text:
            case GCMessageType_At:
                _cellClassName = @"QX9_GCTextMessageTableViewCell_MY7";
                break;
                // 语音消息
            case GCMessageType_Voice:
                _cellClassName = @"QX9_GCVoiceMessageTableViewCell_MY7";
                break;
                // 图片消息
            case GCMessageType_Image:
                _cellClassName = @"QX9_GCImageMessageTableViewCell_MY7";
                break;
            case GCMessageType_Image_fen:
                _cellClassName = @"QX9_GCImageMessageTableViewCell_MY7";
                break;
            case GCMessageType_wish:
                _cellClassName = @"QX9_GCWishMessageTableViewCell_MY7";
                break;
            case GCMessageType_levelup:
                _cellClassName = @"QX9_GCWishLevelupMessageTableViewCell_MY7";
                break;
                // 视频
            case GCMessageType_Video:
                _cellClassName = @"QX9_GCVideoMessageTableViewCell_MY7";
                break;
                // 礼物消息
            case GCMessageType_Gift:
                _cellClassName = self.msg.conversationType == GCConversationTypeChat ? @"QX9_GCGiftMessageTableViewCell_MY7" : @"QX9_GCGiftGroupMessageTableViewCell_MY7";
                break;
                // 红包消息
            case GCMessageType_Redpacket:
                _cellClassName = @"QX9_GCRedpacketMessageTableViewCell_MY7";
                break;
                // 问答消息
            case GCMessageType_QuestionAnswer:{
                GCQuestionAnswerMessageContent *content = self.msg.content;
                _cellClassName = content.isQuestion ? @"QX9_GCQuestionMessageTableViewCell_MY7" : @"QX9_GCAnswerMessageTableViewCell_MY7";
            }
                break;
                // 音视频通话
            case GCMessageType_RtcAudio:
            case GCMessageType_RtcVideo:
            case GCMessageType_AudioEnergy:
            case GCMessageType_VideoEnergy:
                _cellClassName = @"QX9_GCRtcMessageTableViewCell_MY7";
                break;
            case GCMessageType_RtcInvite:
                _cellClassName = @"QX9_GCRtcInviteMessageTableViewCell_MY7";
                break;
                // 家族邀请消息
            case GCMessageType_FamilyInvite:
                _cellClassName = @"QX9_GCFamilyInviteMessageTableViewCell_MY7";
                break;
                // 家族语聊房邀请消息
            case GCMessageType_InviteFriendJoinRoom:
                _cellClassName = @"QX9_GCFamilyInviteMessageTableViewCell_MY7";
                break;
                // 娱乐语聊房邀请消息
            case GCMessageType_InviteFriendJoinPlayRoom:
                _cellClassName = @"QX9_GCPlayRoomInviteMessageTableViewCell_MY7";
                break;
                // 空投消息
            case GCMessageType_AirDrop:
                _cellClassName = @"QX9_GCAirDropMessageTableViewCell_MY7";
                break;
                // 动态私信消息
            case GCMessageType_Moment:
                _cellClassName = @"QX9_GCMomentMessageTableViewCell_MY7";
                break;
                // 骰子、猜拳消息
            case GCMessageType_Dice:
            case GCMessageType_FingerGuessing:
                _cellClassName = @"QX9_GCGameMessageTableViewCell_MY7";
                break;
                // 赠送贵族消息
            case GCMessageType_PresentNobel:
                _cellClassName = @"QX9_GCPresentNobelMessageTableViewCell_MY7";
                break;
                // 回复消息
            case GCMessageType_Reply:
                _cellClassName = @"QX9_GCReplyMessageTableViewCell_MY7";
                break;
                // 1000小助手系统消息
            case GCMessageType_System1000:
                _cellClassName = @"QX9_GCLinkTextMessageTableViewCell_MY7";
                break;
            
            case GCMessageType_Assistant: {
                GCAssistantMessageContent *content = self.msg.content;
                if (content.type == GCAssistantTypeActivity) {
                    _cellClassName = @"QX9_GCAssistantActivityMessageCell_MY7";
                } else {
                    _cellClassName = @"QX9_GCAssistantNormalMessageCell_MY7";
                }
            }
                break;
                
            case GCMessageType_System10001:{
               
                if(self.msg.contentType ==  GCSystemContentType_RtcAlertTips){
                    _cellClassName = @"QX9_GCTipMessageAlertStyleCell_MY7";
                }else if(self.msg.contentType ==  GCSystemContentType_ReachedIntimacyLevelAlert ||
                         self.msg.contentType ==  GCSystemContentType_FemaleReachedIntimacyLevelAlert){
                    _cellClassName = @"QX9_GCTipIntimacyAlertStyleCell_MY7";
                }else if(self.msg.contentType ==  GCSystemContentType_MomentCardInfo ||
                         self.msg.contentType ==  GCSystemContentType_MomentCardInfo_DisplayList){
                    // 动态卡片
                    _cellClassName = @"QX9_GCTipMomentCardInfoCell_MY7";
                }
                else{
                    _cellClassName = @"QX9_GCTipMessageTableViewCell_MY7";
                }
                
                break;
            }
            
                // 其他，当作提示消息处理
            default:
                _cellClassName = @"QX9_GCTipMessageTableViewCell_MY7";
                break;
        }
    }
    return _cellClassName;
}


#pragma mark - 计算聊天消息高度
/// 计算消息高度
- (CGFloat)cell_H {
    if (_cell_H <= 0) {
        BOOL needAddNickNameH = YES;//是否需要显示昵称高度
        switch (_msg.msgType) {

                // 纯文本消息
            case GCMessageType_Text:
            case GCMessageType_At:
                [self makeTextCell_H];
                break;
                
                // 语音消息
            case GCMessageType_Voice:
                _cell_H = Min_Cell_H;
                break;
                
                // 图片消息
            case GCMessageType_Image:
                _cell_H = self.image_size.height;
                break;
            case GCMessageType_Image_fen:
//                self.image_size.height = 104;
//                self.image_size.width = 104;
                _cell_H = 104;
                break;
            case GCMessageType_wish:
                _cell_H = 130;
                break;
            case GCMessageType_levelup:
                _cell_H = 98;
                break;
                
                // 视频消息
            case GCMessageType_Video:
                _cell_H = self.video_size.height;
                break;

                // 礼物消息
            case GCMessageType_Gift:
                _cell_H = self.msg.conversationType == GCConversationTypeGroupChat ? 90 : 90;
               // _box_W = 134;
                break;
                
                // 红包消息
            case GCMessageType_Redpacket:
                _cell_H = 81;
                break;
                
                //回复消息
            case GCMessageType_Reply:
                [self makeReplyCell_H];
                break;
            
                // 问答消息
            case GCMessageType_QuestionAnswer:
                [self makeQuestionAnswerCell_H];
                break;
                
                // 音视频消息
            case GCMessageType_RtcAudio:
            case GCMessageType_RtcVideo:
            case GCMessageType_AudioEnergy:
            case GCMessageType_VideoEnergy:
                [self makeRtcCellH];
               
                break;
                
                // 音视频邀请消息
            case GCMessageType_RtcInvite:
                _cell_H = _msg.isSender ? 75 : 115;
                _box_W = 198;
                break;
                
                // 家族邀请消息、家族语聊房邀请消息
            case GCMessageType_FamilyInvite:
            case GCMessageType_InviteFriendJoinRoom:
                _cell_H = 116;
                _box_W = 198;
                break;
                
                // 娱乐语聊房邀请消息
            case GCMessageType_InviteFriendJoinPlayRoom:
                _cell_H = 112;
                _box_W = 198;
                break;
                
                // 赠送贵族消息
            case GCMessageType_PresentNobel:
                _cell_H = 114;
                _box_W = 198;
                break;
                
                // 骰子、猜拳消息
            case GCMessageType_Dice:
            case GCMessageType_FingerGuessing:
                _cell_H = 56;
                _box_W = 56;
                break;
                
                // 动态私信消息
            case GCMessageType_Moment:
                _cell_H = 64;
                _box_W = 198;
                break;
                
                // 空投消息
            case GCMessageType_AirDrop:
                _cell_H = 60;
                _box_W = 140;
                break;
                
                // 小助手系统消息
            case GCMessageType_System1000:
                [self makeSystem1000Cell_H];
                break;
            case GCMessageType_Assistant:
                [self makeAssistantCellH];
                break;
                // 系统消息及其他消息
                
            case GCMessageType_System10001:{
                
                if (_msg.contentType == GCSystemContentType_MomentCardInfo ||
                    _msg.contentType == GCSystemContentType_MomentCardInfo_DisplayList) {
                    
                    [self makeSystem10001MomentCardInfoCell_H];
                }else{
                    [self makeSystem10001RtcTipsCell_H];
                }
                
                
            }
               
                break;
            default:
                needAddNickNameH = NO;
                [self makeSystemCell_H];
                break;
        }
        // 添加Cell间距
        _cell_H += GCMessageStyle.cell_space_H;
        // 计算底部金币积分的高度
        if (self.showBottom && _msg.msgType != GCMessageType_System) _cell_H += 16;
        // 计算消息时间的高度
        if (self.msg.showCellTime) _cell_H += (GCMessageStyle.time_H + GCMessageStyle.cell_space_H);
        //昵称显示高度
        _cell_H += needAddNickNameH ? _msg.style.nickName_H : 0;
    }
    return _cell_H;
}

/// 计算纯文本消息高度
- (void)makeTextCell_H {
    GCTextMessageContent *content = _msg.content;
    CGFloat content_W = UIScreen.mainScreen.bounds.size.width - 128 - 14 *2;
    CGFloat text_H = [content.text sizeThatFits:CGSizeMake(content_W, CGFLOAT_MAX) font:GCFont_Regular(14) lineBreakMode:NSLineBreakByCharWrapping].height;
    _cell_H = fmax(ceilf(text_H) + 20, Min_Cell_H);
}

/// 计算回复消息高度
- (void)makeReplyCell_H {
    GCReplyMessageContent *content = _msg.content;
    CGFloat topH = 0;
    if (content.sendType == GCMessageType_Text ||
        content.sendType == GCMessageType_At) {
        GCTextMessageContent *textContent = [GCTextMessageContent yy_modelWithJSON:content.sendContent];
        CGFloat content_W = UIScreen.mainScreen.bounds.size.width - 128 - 18*2;
        NSString *byReplyString = [NSString stringWithFormat:@"%@:%@",_msg.sender.nickname,textContent.text];
        UILabel *lb = [UILabel new];
        lb.text = byReplyString;
        lb.numberOfLines = 2;
        lb.font = GCFont_Regular(12);
        CGSize size = [lb sizeThatFits:CGSizeMake(content_W, CGFLOAT_MAX)];
        CGFloat text_H = size.height;
        topH = fmax(ceilf(text_H), 20);

    }
    CGFloat bottomH = 0;
    if (content.replyType == GCMessageType_Text ||
        content.replyType == GCMessageType_At) {
        GCTextMessageContent *textContent = [GCTextMessageContent yy_modelWithJSON:content.replyContent];
        CGFloat content_W = UIScreen.mainScreen.bounds.size.width - 128 - 16*2;
        CGFloat text_H = [textContent.text sizeThatFits:CGSizeMake(content_W, CGFLOAT_MAX) font:GCFont_Regular(14) lineBreakMode:NSLineBreakByCharWrapping].height;
        bottomH = fmax(ceilf(text_H), 22);
    }
    _cell_H = ceilf(10 + 6 + topH + 6 + 12 + bottomH + 12);
}

/// 计算问答消息高度
- (void)makeQuestionAnswerCell_H {
    GCQuestionAnswerMessageContent *content = _msg.content;
    if (content.isQuestion) {
        CGFloat content_W = UIScreen.mainScreen.bounds.size.width - 187;
        CGFloat text_H = [content.desc sizeThatFits:CGSizeMake(content_W, CGFLOAT_MAX) font:GCFont_Regular(16) lineBreakMode:NSLineBreakByCharWrapping].height;
        text_H = fmax(ceilf(text_H) + 20, Min_Cell_H);//问题文本高度
//                    if (content.answerToMsgId > 0) {
//                        _cell_H = text_H;
//                    } else {
            //按钮背景高度
            CGFloat btnBg_H = 10 + 34 * content.answers.count + (content.answers.count - 1) *12 + 10;
            _cell_H = text_H + 10 + ceilf(btnBg_H);
//                    }
    } else {
        
        
        NSString *text = [NSString stringWithFormat:@"问:%@\n答:%@",content.desc,content.answerString];
        CGFloat content_W = UIScreen.mainScreen.bounds.size.width - 187;
        CGFloat text_H = [text sizeThatFits:CGSizeMake(content_W, CGFLOAT_MAX) font:GCFont_Regular(16) lineBreakMode:NSLineBreakByCharWrapping].height;
        _cell_H = fmax(text_H + 20, Min_Cell_H);
    }
}

/// 计算系统消息高度
- (void)makeSystemCell_H {
    GCSystemMessageContent *content = _msg.content;
    switch (content.type) {
                        
        // 提示消息或无法识别的消息
        default: {
            CGFloat content_W = UIScreen.mainScreen.bounds.size.width - 32 - 24;
            YYLabel *lb = [YYLabel new];
            lb.textVerticalAlignment = YYTextVerticalAlignmentTop;
            if (content.attributeText.length) {
                lb.attributedText = content.attributeText;
            } else {
                lb.text = content.text;
            }
            lb.numberOfLines = 0;
            lb.font = GCFont_Regular(14);
            CGSize size = [lb sizeThatFits:CGSizeMake(content_W, CGFLOAT_MAX)];
            _content_W = ceilf(size.width) + 10;
            _cell_H = fmax(ceilf(size.height) + 20, Min_Cell_H);
        }
            break;
    }
}



- (void)makeSystem10001RtcTipsCell_H
{
    GCSystemMessageContent *content = _msg.content;
    
    CGFloat content_W = UIScreen.mainScreen.bounds.size.width - 35*2;
    CGFloat maxLbWidth = content_W - 15*2;
    
    YYLabel *lb = [YYLabel new];
    lb.textVerticalAlignment = YYTextVerticalAlignmentTop;
    if (content.attributeText.length) {
        lb.attributedText = content.attributeText;
    } else {
        lb.text = content.text;
    }
    lb.numberOfLines = 0;
    lb.font = GCFont_Regular(14);
    CGSize size = [lb sizeThatFits:CGSizeMake(maxLbWidth, CGFLOAT_MAX)];
    
    CGFloat lbH = size.height + 5;
   
    
   // CGFloat leftH = (_msg.showCellTime ? (GCMessageStyle.time_H + GCMessageStyle.cell_space_H*2) : GCMessageStyle.cell_space_H);
    
    CGFloat btnH = 40;
    if(Screen_W < 375){
        btnH = 35;
    }
    _content_W = content_W;
    _cell_H = 15 + lbH + 20 + btnH +10;
    
}


- (void)makeSystem10001MomentCardInfoCell_H
{
   // GCSystemMessageContent *content = _msg.content;
    CGFloat content_W = UIScreen.mainScreen.bounds.size.width - 42*2;
    _content_W = content_W;
    _cell_H = 74 + GCMessageStyle.cell_space_H;
    
    
}

/// 计算1000系统消息高度
- (void)makeSystem1000Cell_H {
    GCSystemMessageContent *content = _msg.content;
    switch (content.type) {
                        
        // 提示消息或无法识别的消息
        default: {
            CGFloat content_W = UIScreen.mainScreen.bounds.size.width - 128 - 28;
            YYLabel *lb = [YYLabel new];
            lb.textVerticalAlignment = YYTextVerticalAlignmentTop;
            lb.textAlignment = NSTextAlignmentLeft;

            if (content.attributeText.length) {
                lb.attributedText = content.attributeText;
            } else {
                lb.text = content.text;
            }
            lb.numberOfLines = 0;
            lb.font = GCFont_Regular(16);
            CGSize size = [lb sizeThatFits:CGSizeMake(content_W, CGFLOAT_MAX)];
            _content_W = ceilf(size.width);
            _cell_H = fmax(ceilf(size.height) + 20, Min_Cell_H);
        }
            break;
    }
}

///计算活动助手cell高度
- (void)makeAssistantCellH {
    GCAssistantMessageContent *content = self.msg.content;
    CGFloat content_W = 260 - 10*2;
    UILabel *titleLab = [UILabel new];
    titleLab.font = GCFont_Regular(14);
    titleLab.numberOfLines = content.type == GCAssistantTypeActivity ? 2 : 0;
    titleLab.text = content.type == GCAssistantTypeActivity ? content.title : content.content;
    CGSize size = [titleLab sizeThatFits:CGSizeMake(content_W, CGFLOAT_MAX)];
    
    if (content.type == GCAssistantTypeActivity) {
        _cell_H = 100 + 4 + ceilf(size.height) + 30;
        _box_W = 260;
    } else {
        float h = 10 + ceilf(size.height) + 10;
        if (content.btnText.length) {
            h += 41;
            _box_W = 260;
        } else {
            _box_W = fmin(ceilf(size.width) + 20, 260);
        }
        _cell_H = fmax(h, Min_Cell_H);
    }
}


- (void)makeRtcCellH
{
    
   // _cell_H = 60;
    
    CGFloat normalH = 60;
    
    GCRtcMessageContent *content = _msg.content;
    
    if(![content showPointOrIntimacy]){
        _cell_H = normalH;
        
        _rtc_contentH = 0;
        _content_W = 0;
        
        return;
    }
    
    
    CGFloat content_W = UIScreen.mainScreen.bounds.size.width - 32 - 24;
    YYLabel *lb = [YYLabel new];
    lb.textVerticalAlignment = YYTextVerticalAlignmentTop;
    if (content.attributeText.length) {
        lb.attributedText = content.attributeText;
    }
    
    lb.numberOfLines = 0;
    lb.font = GCFont_Regular(12);
    CGSize size = [lb sizeThatFits:CGSizeMake(content_W, CGFLOAT_MAX)];
    
    _rtc_contentH = ceilf(size.height) + 11;
    _content_W = ceilf(size.width) + 24+2;
    _cell_H = normalH + 14+ _rtc_contentH;
}


#pragma mark - 语聊房高度计算
/// 语聊房cell高度
- (CGFloat)roomCell_H {
    if (_roomCell_H <= 0) {
        CGFloat content_W = UIScreen.mainScreen.bounds.size.width - 35 - GCScaleFloat(92);
        CGSize size = [YYTextLayout layoutWithContainerSize:CGSizeMake(content_W, CGFLOAT_MAX) text:_msg.displayRoomContent].textBoundingSize;
        _content_H = size.height;
        _content_W = size.width;
        switch (_msg.contentType) {

                // 官方提示消息，间距比较小
            case GCSystemContentType_Room_SystemTip: {
                _roomCell_H = fmax(_content_H + 12, Min_RoomCell_H);
                _box_W = fmax(_content_W + 35, Min_RoomContent_W);
            }
                break;
            case GCSystemContentType_Room_TV:
            {
                _roomCell_H = 3 + fmax(ceil(_content_H), Min_RoomCell_H) + 6 + 26 + 15;
                _box_W = Screen_W - 20;
            }
                break;
                // 其他消息
            default:
                _roomCell_H = fmax(_content_H + 20, Min_RoomCell_H);
                _box_W = fmax(_content_W + 35, Min_RoomContent_W);
                break;
        }
    }
    return _roomCell_H;
}


@end

//
//  LHMessageModel.m
//  LeHuanApp
//
//  Created by twksky on 2024/12/20.
//

#import "LHMessageModel.h"


@implementation LHOnlineModel : NSObject

@end

@implementation LHBodyModel

-(NSString *)text{
    if (_text == nil || _text.length <= 0) {
        return _content;
    }
    return _text;
}

-(NSString *)content{
    if (_content == nil || _content.length <= 0) {
        return @"";
    }
    return _content;
}

@end

@implementation LHMessageModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
             @"body" : [LHBodyModel class],
             @"sendUser" : [LHSamlUsrModel class],
             @"data" : [LHBodyModel class]
             };
}

-(void)setDeliveryState:(Go_Socket_Send_DeliveState)deliveryState{
    _deliveryState = deliveryState;
}

-(void)setType:(NSString *)type{
    _type = type;
    if ([type isEqual:@"NOTICE"]) {
        self.socketEnum = Go_Socket_Type_Notice;
        return;
    }
    if ([type isEqual:@"USER_TEXT"]) {
        self.socketEnum = Go_Socket_Type_Text;
        return;
    }
    if ([type isEqual:@"USER_AUDIO"]) {
        //私信语音
        self.socketEnum = Go_Socket_Type_Audio;
        return;
    }
    if ([type isEqual:@"USER_IMAGE"]) {
        //私信图片
        self.socketEnum = Go_Socket_Type_Image;
        return;
    }
}

-(void)setTypeEnum:(Go_Socket_Type)socketEnum{
    //这是服务端de，
    _socketEnum = socketEnum;
    if (_type.length != 0) {
        return;
    }
    if (socketEnum == Go_Socket_Type_Text) {
        self.type = @"USER_TEXT";
        return;
    }
    if (socketEnum == Go_Socket_Type_Audio) {
        //私信语音
        self.type = @"USER_AUDIO";
        return;
    }
    if (socketEnum == Go_Socket_Type_Image) {
        //私信图片
        self.type = @"USER_IMAGE";
        return;
    }
}

-(NSString *)lh_StringMsgList_Func{
    
//TODO g
    if (self.socketEnum == Go_Socket_Type_Audio) {
        return @"[语音]";
    }
    else if (self.socketEnum == Go_Socket_Type_Image) {
        return @"[图片]";
    }
    else if (self.socketEnum == Go_Socket_Type_Notice) {
//        @try {
//            NSAttributedString *bodyAttStr = [[NSAttributedString alloc] initWithData:[_body.content dataUsingEncoding:NSUnicodeStringEncoding] options:@{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType} documentAttributes:nil error:nil];
//            return bodyAttStr.string;
//        } @catch (NSException *exception) {
//            NSAttributedString *bodyAttStr = [[NSAttributedString alloc] initWithData:[_body.content dataUsingEncoding:NSUnicodeStringEncoding] options:@{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType} documentAttributes:nil error:nil];
//            return @"错误信息";
//        } @finally {
//
//        }
        if (_sendUser.userId == Go_Socket_MSG_UID_Sys_1) {
            return @"Junior Music room, come in and listen to light music";
        }
        if (_sendUser.userId == Go_Socket_MSG_UID_Sys_2) {
            return @"Intermediate music room, let's exchange, learn and share music bit by bit, work hard";
        }
        if (_sendUser.userId == Go_Socket_MSG_UID_Sys_3) {
            return @"Superior music room, super music skills text communication";
        }
//        if (_sendUser.userId == Go_Socket_MSG_UID_Sys_4) {
//            return @"测试而已";
//        }
        return @"You have no new system notification";
    }
    else if (_body.text == nil || [_body.text isEqual:@""]) {
        return @"";
    }else{
        return _body.text;
    }
}

-(LHBodyModel *)body{
    if (!_body) {
        _body = [LHBodyModel new];
    }
    if (_body.text == nil || [_body.text isEqual:@""]) {
        if (self.socketEnum == Go_Socket_Type_Notice) {
            NSAttributedString *bodyAttStr = [[NSAttributedString alloc] initWithData:[_body.content dataUsingEncoding:NSUnicodeStringEncoding] options:@{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType} documentAttributes:nil error:nil];
            _body.text = bodyAttStr.string;
            
        }else{
            _body.text = [self lh_StringMsgList_Func];//***************前后呼应
        }
        return _body;
    }else{
        return _body;
    }
    return _body;
}

-(LHBodyModel *)data{
    if (!_data) {
        _data = [LHBodyModel new];
    }
    return _data;
}

-(LHSamlUsrModel *)sendUser{
    if (!_sendUser) {
        _sendUser = [LHSamlUsrModel new];
    }
    return _sendUser;
}
-(LHSamlUsrModel *)toUser{
    if (!_toUser) {
        _toUser = [LHSamlUsrModel new];
    }
    return _toUser;
}

-(int)caozUID{
    if (self.isME) {
        if (self.toUser.userId) {
            _caozUID = self.toUser.userId;
        }else{
            _caozUID = self.sendUser.userId;//异常
        }
    }else{
        if (self.sendUser.userId) {
            _caozUID = self.sendUser.userId;
        }else{
            _caozUID = self.toUser.userId;//异常
        }
    }
    return _caozUID;
}

-(BOOL)isME{
    if (self.sendUser.userId==2502) {
        _isME = YES;
    }else{
        _isME = NO;
    }
    return _isME;
}

@end

@implementation LHSamlUsrModel : NSObject

-(LHOnlineModel *)online{
    if (!_online) {
        _online = [LHOnlineModel new];
    }
    return _online;
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{@"online" : [LHOnlineModel class]
//             ,@"detail" : [MDetail class]
    };
}

+ (NSDictionary *)modelCustomPropertyMapper
{
    return @{
            
    };
}

@end

@implementation LHMessageFrameModel

-(void)setTimeH:(CGFloat)timeH{
    _timeH = timeH;
}

- (void)setModel:(LHMessageModel *)model
{
    _model = model;
    
    CGFloat textMargin    = 1.5;
    CGFloat timeH = 0;
    CGFloat headToView    = 10;
    CGFloat headToBubble  = 8;
    CGFloat headWidth     = 45;
    CGFloat cellMargin    = 10;
    CGFloat qiPaoPadding = 10;
    
    CGFloat arrowNextToW    = 8;      // 气泡箭头
    CGFloat topViewH      = 0;
    CGFloat cellMinW      = 60;     // cell的最小宽度值,针对文本
    
    if (self.report) {
        
        if (!model.isME) {
            headToView = 40;
        }
    }
    
//    if (model.sendTime>Chat_TheLastTime) {
        if ([LHAppUtiTool showMiChatTimeToNowTimeFunc:model.sendTime last:Chat_TheLastTime]) {
            
            timeH = 36;
            Chat_TheLastTime = model.sendTime;
            NSLog(@"Chat_TheLastTime:  %zd",Chat_TheLastTime);
        }
//    }
    
    if (_timeH>0) {
        timeH = _timeH;
    }else{
        _timeH = timeH;
    }
    
    CGSize timeSize  = CGSizeMake(0, 0);
    
    if (model.isME) {
        //主动发送
        cellMinW = timeSize.width + arrowNextToW + qiPaoPadding*2;
        CGFloat headX = fScreenWidth - headToView - headWidth;
        _lh_HeadFrame = CGRectMake(headX, cellMargin+timeH, headWidth, headWidth);
        if (model.socketEnum == Go_Socket_Type_Text) {
            // 文字
            CGSize miChatLabelSize = [self textSize:model.body.text];
            CGSize qiPaoSize     = CGSizeMake(miChatLabelSize.width + qiPaoPadding * 2 + arrowNextToW, miChatLabelSize.height + qiPaoPadding * 2);
            
            _lhQiPViewFrame          = CGRectMake(CGRectGetMinX(_lh_HeadFrame) - headToBubble - qiPaoSize.width, cellMargin+topViewH+timeH, qiPaoSize.width, qiPaoSize.height);
            CGFloat x             = CGRectGetMinX(_lhQiPViewFrame)+qiPaoPadding;
            _lh_chatTextLabel_Frame           = CGRectMake(x, textMargin+topViewH + cellMargin + qiPaoPadding+timeH, miChatLabelSize.width, miChatLabelSize.height);
            _lh_lh_cellH_ = MAX(CGRectGetMaxY(_lhQiPViewFrame), CGRectGetMaxY(_lh_HeadFrame)) + cellMargin;
            _lh_cache_ = YES;
        }
        else if (model.socketEnum == Go_Socket_Type_Image) {
            // 图片
            CGSize miChatLabelSize = CGSizeMake(140, 140);
            CGSize qiPaoSize     = CGSizeMake(140, 140);
            
            if (_lhQiPViewFrame.size.height == 0) {
                _lhQiPViewFrame          = CGRectMake(CGRectGetMinX(_lh_HeadFrame) - headToBubble - qiPaoSize.width, cellMargin+topViewH+timeH, qiPaoSize.width, qiPaoSize.height);
            }else{
                _lhQiPViewFrame          = CGRectMake(CGRectGetMinX(_lh_HeadFrame) - headToBubble - qiPaoSize.width, cellMargin+topViewH+timeH, _lhQiPViewFrame.size.width, _lhQiPViewFrame.size.height);
            }
            CGFloat x             = CGRectGetMinX(_lhQiPViewFrame)+qiPaoPadding;
            _lh_chatTextLabel_Frame           = CGRectMake(x, textMargin+topViewH + cellMargin + qiPaoPadding+timeH, miChatLabelSize.width, miChatLabelSize.height);
            _lh_lh_cellH_ = MAX(CGRectGetMaxY(_lhQiPViewFrame), CGRectGetMaxY(_lh_HeadFrame)) + cellMargin;
            _lh_cache_ = YES;
        }
        else if (model.socketEnum == Go_Socket_Type_Audio) {
            // 语音
            CGSize miChatLabelSize = [self textSize:Str(@"        %zd \"",self.model.body.seconds)];
            CGSize qiPaoSize     = CGSizeMake(miChatLabelSize.width + qiPaoPadding * 2 + arrowNextToW, miChatLabelSize.height + qiPaoPadding * 2);
            
            _lhQiPViewFrame          = CGRectMake(CGRectGetMinX(_lh_HeadFrame) - headToBubble - qiPaoSize.width, cellMargin+topViewH+timeH, qiPaoSize.width, qiPaoSize.height);
            CGFloat x             = CGRectGetMinX(_lhQiPViewFrame)+qiPaoPadding;
            _lh_chatTextLabel_Frame           = CGRectMake(x, textMargin+topViewH + cellMargin + qiPaoPadding+timeH, miChatLabelSize.width, miChatLabelSize.height);
            _lh_lh_cellH_ = MAX(CGRectGetMaxY(_lhQiPViewFrame), CGRectGetMaxY(_lh_HeadFrame)) + cellMargin;
            _lh_cache_ = YES;
        }
        CGFloat activityX = _lhQiPViewFrame.origin.x-40-10;
        CGFloat activityY = (MAX(CGRectGetMaxY(_lhQiPViewFrame), CGRectGetMaxY(_lh_HeadFrame)) + cellMargin + timeH)/2-20;
        CGFloat activityW = 40;
        CGFloat activityH = 40;
        _lh_activity_Frame        = CGRectMake(activityX, activityY, activityW, activityH);
        _lh_retry_Frame     = CGRectMake(activityX, activityY+6, 40, 22);;
        //
    } else {
        // 接收者
        _lh_HeadFrame   = CGRectMake(headToView, cellMargin+timeH, headWidth, headWidth);
        CGSize nameSize       = CGSizeMake(0, 0);
        cellMinW = nameSize.width + 6 + timeSize.width; // 最小宽度
        
        if (model.socketEnum == Go_Socket_Type_Text) {
            CGSize miChatLabelSize = [self textSize:model.body.text];
            
            CGSize qiPaoSize = CGSizeMake(miChatLabelSize.width + qiPaoPadding * 2 + arrowNextToW, miChatLabelSize.height + qiPaoPadding * 2);
            
            _lhQiPViewFrame  = CGRectMake(CGRectGetMaxX(_lh_HeadFrame) + headToBubble, cellMargin+topViewH+timeH, qiPaoSize.width, qiPaoSize.height);
            CGFloat x     = CGRectGetMinX(_lhQiPViewFrame) + qiPaoPadding + arrowNextToW;
            
            _lh_chatTextLabel_Frame   = CGRectMake(x, textMargin+cellMargin + qiPaoPadding + topViewH+timeH, miChatLabelSize.width, miChatLabelSize.height);
            _lh_lh_cellH_ = MAX(CGRectGetMaxY(_lhQiPViewFrame), CGRectGetMaxY(_lh_HeadFrame)) + cellMargin;
            _lh_cache_ = YES;
        }
        else if (model.socketEnum == Go_Socket_Type_Image) {
            // 图片
            CGSize miChatLabelSize = CGSizeMake(140, 140);
            CGSize qiPaoSize = CGSizeMake(140, 140);
            
            if (_lhQiPViewFrame.size.height == 0) {
                _lhQiPViewFrame          = CGRectMake(CGRectGetMaxX(_lh_HeadFrame) + headToBubble, cellMargin+topViewH+timeH, qiPaoSize.width, qiPaoSize.height);
            }else{
                _lhQiPViewFrame          = CGRectMake(CGRectGetMaxX(_lh_HeadFrame) - headToBubble - qiPaoSize.width, cellMargin+topViewH+timeH, _lhQiPViewFrame.size.width, _lhQiPViewFrame.size.height);
            }
            
            CGFloat x     = CGRectGetMinX(_lhQiPViewFrame) + qiPaoPadding + arrowNextToW;
            
            _lh_chatTextLabel_Frame   = CGRectMake(x, textMargin+cellMargin + qiPaoPadding + topViewH+timeH, miChatLabelSize.width, miChatLabelSize.height);
            _lh_lh_cellH_ = MAX(CGRectGetMaxY(_lhQiPViewFrame), CGRectGetMaxY(_lh_HeadFrame)) + cellMargin;
            _lh_cache_ = YES;
        }
        else if (model.socketEnum == Go_Socket_Type_Audio) {
            // 语音
            CGSize miChatLabelSize = [self textSize:Str(@"        %zd \"",self.model.body.seconds)];
            
            CGSize qiPaoSize = CGSizeMake(miChatLabelSize.width + qiPaoPadding * 2 + arrowNextToW, miChatLabelSize.height + qiPaoPadding * 2);
            
            _lhQiPViewFrame  = CGRectMake(CGRectGetMaxX(_lh_HeadFrame) + headToBubble, cellMargin+topViewH+timeH, qiPaoSize.width, qiPaoSize.height);
            CGFloat x     = CGRectGetMinX(_lhQiPViewFrame) + qiPaoPadding + arrowNextToW;
            
            _lh_chatTextLabel_Frame   = CGRectMake(x, textMargin+cellMargin + qiPaoPadding + topViewH+timeH, miChatLabelSize.width, miChatLabelSize.height);
            _lh_lh_cellH_ = MAX(CGRectGetMaxY(_lhQiPViewFrame), CGRectGetMaxY(_lh_HeadFrame)) + cellMargin;
            _lh_cache_ = YES;
        }
        else if (model.socketEnum == Go_Socket_Type_Notice){
            
            CGFloat miChatLabelSize = [self sysTextSize:model.body.content];
                
            _lh_lh_cellH_ = 8 + 70 + miChatLabelSize + 12 + 10;
            
            if (model.body.image) {
                _lh_lh_cellH_ = _lh_lh_cellH_ +((fScreenWidth-16*4)/312.f*97.f)+6;
            }
            if (model.body.btnText.length > 0) {
                _lh_lh_cellH_ = _lh_lh_cellH_ +46-10;
            }
            
            _lh_cache_ = YES;
        }else{
            _lh_lh_cellH_ = 0.01f;
            _lh_cache_ = YES;
        }
    }
}
//
//- (void)setlh_First_Model:(BOOL)lh_First_Model{
//    _lh_First_Model = lh_First_Model;
//}

-(CGSize)textSize:(NSString *)str{
    if ((!str)||(str.length==0)) {
        return CGSizeMake(0, 0);
    }
    // 设置label的解析器
    NSMutableAttributedString *text = [[NSMutableAttributedString alloc] initWithString:str];
    text.yy_font = Fnt(16);
    YYLabel *label = [YYLabel new];
    label.textParser = [LHAppUtiTool emojiParserFunc];
    [label.textParser parseText:text selectedRange:NULL];
    
    // 创建文本容器
    YYTextContainer *container = [YYTextContainer new];
    //文本最大宽度
    CGFloat widthConstraintMax = fScreenWidth - 34 - 100 - 50/*多加的一个gap*/;
    if (_report) {
        //举报的时候文本最大宽度
        widthConstraintMax = fScreenWidth - 34 - 100 - 30 - 50/*多加的一个gap*/;
    }
    container.size = CGSizeMake(widthConstraintMax, CGFLOAT_MAX);
    container.maximumNumberOfRows = 0;
    
    // 设置布局
    YYTextLayout *layout = [YYTextLayout layoutWithContainer:container text:text];
    label.textLayout = layout;
//    label.size = layout.textBoundingSize;
    return layout.textBoundingSize;
}

-(CGFloat)sysTextSize:(NSString *)str{
//    if ((!str)||(str.length==0)) {
//        return CGSizeMake(0, 0);
//    }
//    // 设置label的解析器
//    NSMutableAttributedString *text = [[NSMutableAttributedString alloc] initWithString:str];
//    text.yy_font = Fnt(17);
//    YYLabel *label = [YYLabel new];
//    label.textParser = [LHAppUtiTool emojiParserFunc];
//    [label.textParser parseText:text selectedRange:NULL];
//
//    // 创建文本容器
//    YYTextContainer *container = [YYTextContainer new];
//    container.size = CGSizeMake(fScreenWidth - 16*4, CGFLOAT_MAX);
//    container.maximumNumberOfRows = 0;
//
//    // 设置布局
//    YYTextLayout *layout = [YYTextLayout layoutWithContainer:container text:text];
//    label.textLayout = layout;
////    label.size = layout.textBoundingSize;
//    return layout.textBoundingSize;
    NSMutableAttributedString *bodyAttStr = [[NSMutableAttributedString alloc] initWithData:[str dataUsingEncoding:NSUnicodeStringEncoding] options:@{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType} documentAttributes:nil error:nil];
    CGFloat hhhh = [LHAppUtiTool lh_db_GetLabelHeightToText:bodyAttStr.string width:fScreenWidth - 16*4 font:17];
    return hhhh+ceil(hhhh/19.f)*lh_db_sysMessage_gap_+lh_db_sysMessage_gap_+lh_db_sysMessage_gap_;
//    return hhhh+28;
}

@end

@implementation LHRoomMModel

-(CGFloat)lh_cellH_{
    if (_lh_cellH_ == 0) {
        _lh_cellH_ = [self sysTextSize:_text];
    }
    return _lh_cellH_;
}

-(CGFloat)sysTextSize:(NSString *)str{
    NSMutableAttributedString *bodyAttStr = [[NSMutableAttributedString alloc] initWithData:[str dataUsingEncoding:NSUnicodeStringEncoding] options:@{NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType} documentAttributes:nil error:nil];
    CGFloat hhhh = [LHAppUtiTool lh_db_GetLabelHeightToText:bodyAttStr.string width:(fScreenWidth - 16*2 - 88 - 16*2 - 10 - 48 - 18 - 64)  font:17];
    return hhhh+38+20;
}

@end


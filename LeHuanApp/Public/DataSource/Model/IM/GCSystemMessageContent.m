//
//  GCSystemMessageContent.m
//  GCPublic
//
//  Created by apple on 2022/2/18.
//

#import "GCSystemMessageContent.h"
#import "GCPublic.h"
#import "GCDataSource.h"
#import "MWDataSync+Extension.h"
#import "AttributedStringCommon.h"

@implementation GCSystemMessageContent

#pragma mark - Getter
+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"relationMsgId" : @"msgId",
    };
}

- (GCMessageType)msgType {
    return GCMessageType_System;
}

- (NSString *)text {
    if (!_text) {
        _text = GCKey_UnsupportMsg;
    }
    return _text;
}

/// 获取富文本
- (NSMutableAttributedString *)attributeText {
    if (!_attributeText) {
        _attributeText = self.makeAttribute;
    }
    return _attributeText;
}

/// 构造富文本，子类通过重载该方法实现各自的富文本构造
- (NSMutableAttributedString *)makeAttribute {
    // 如果没有使用子类，则可直接根据type来判断
//    switch (self.type) {
//            // 默认
//        default:
//            break;
//    }
    return nil;
}


#pragma mark - 构造Content
/// 构造自定义content
+ (GCSystemMessageContent *)contentWithType:(GCSystemContentType)type payload:(NSDictionary *)payload {
    GCSystemMessageContent *content = [GCSystemMessageContent new];
    content.type = type;
    content.payload = payload;
    return content;
}

/// 构造提示消息content
+ (GCSystemMessageContent *)contentWithTipText:(NSString *)text contentType:(GCSystemContentType)contentType relationMsgId:(int64_t)relationMsgId {
    GCSystemMessageContent *content = [GCSystemMessageContent new];
    content.type = contentType;
    content.text = text;
    content.relationMsgId = relationMsgId;
    return content;
}

+ (GCSystemMessageContent *)contentWithTipsTextArray:(NSArray *)textArray {
    
    NSMutableArray *tipArr = [NSMutableArray new];
    for (NSString *text1 in textArray) {
        NSMutableArray *contentArray1 = [NSMutableArray new];
        NSArray *array = [text1 componentsSeparatedByString:@"|1|"];
        for (NSString *subStr in array) {
            NSArray *subArray = [subStr componentsSeparatedByString:@"|2|"];
            for (NSString *subStr in subArray) {
                NSArray *subArray1 = [subStr componentsSeparatedByString:@"{2:"];
                GCSystemContentLinkType type = [subArray1[0] integerValue];
                int64_t targetId = [subArray1[1] longLongValue];
                GCServiceTipMessageModel *model = [GCServiceTipMessageModel modelWithText:subArray1[2] linkType:type color:nil targetId:targetId];
                [contentArray1 addObject:model];
            }
        }
        [tipArr addObject:contentArray1];
    }
    
    GCServiceTipMessageContent *sysContent = [GCServiceTipMessageContent new];
    sysContent.type = GCSystemContentType_Service;
    sysContent.tipsArray = tipArr.copy;
    return sysContent;
}


+ (GCSystem1000TipMessageContent *)content1000WithTipsTextArray:(NSArray *)textArray {
    
    NSMutableArray *tipArr = [NSMutableArray new];
    for (NSString *text1 in textArray) {
        NSMutableArray *contentArray1 = [NSMutableArray new];
        NSArray *array = [text1 componentsSeparatedByString:@"|1|"];
        for (NSString *subStr in array) {
            NSArray *subArray = [subStr componentsSeparatedByString:@"|2|"];
            for (NSString *subStr in subArray) {
                NSArray *subArray1 = [subStr componentsSeparatedByString:@"{2:"];
                GCSystemContentLinkType type = [subArray1[0] integerValue];
                int64_t targetId = [subArray1[1] longLongValue];
                NSString *color = @"";
                if (type != GCSystemContentLinkType_None) {
                    color = @"F53A67";
                } else {
                    color = @"2F2F31";
                }
                
                GCServiceTipMessageModel *model = [GCServiceTipMessageModel modelWithText:subArray1[2] linkType:type color:color targetId:targetId];
                [contentArray1 addObject:model];
            }
        }
        [tipArr addObject:contentArray1];
    }
    
    GCSystem1000TipMessageContent *sysContent = [GCSystem1000TipMessageContent new];
    sysContent.type = GCSystemContentType_Service;
    sysContent.tipsArray = tipArr.copy;
    return sysContent;
}


@end


#pragma mark - 后端推送系统消息

@implementation GCServiceTipMessageContent


- (BOOL)isIntimacyAlertMsg
{
    if((self.type ==  GCSystemContentType_ReachedIntimacyLevelAlert || self.type ==  GCSystemContentType_FemaleReachedIntimacyLevelAlert)){
        
        return YES;
    }
    return NO;
}

- (NSMutableAttributedString *)makeAttribute {
    
    NSString *defColorStr = self.msgType == GCMessageType_System1000 ? @"#2F2F31" : @"#FFFFFF";
    NSString *selColorStr = self.msgType == GCMessageType_System1000 ? @"F53A67" : @"FFDF6F";
    
    if([self isIntimacyAlertMsg]){
        defColorStr = @"#222222";
    }
    
    UIFont *font = self.msgType == GCMessageType_System1000 ? Fnt(16) : Fnt(14);
    
    NSMutableAttributedString *attributeText = [[NSMutableAttributedString alloc] init];
    NSMutableString *text = [[NSMutableString alloc] init];
    for (int i = (int)self.tipsArray.count-1; i >= 0; i --) {
        NSArray *subArray = self.tipsArray[i];
        NSMutableString *lineStr = [[NSMutableString alloc] init];//一段文本
        
        NSMutableDictionary *rangeColorDic = [NSMutableDictionary new];//每个range对应的model
        
        for (id v in subArray) {
            GCServiceTipMessageModel *model;
            if ([v isKindOfClass:GCServiceTipMessageModel.class]) {
                model = v;
            } else {
                model = [GCServiceTipMessageModel yy_modelWithJSON:v];
            }
            [rangeColorDic setValue:model forKey:NSStringFromRange(NSMakeRange(lineStr.length, model.text.length))];
            [lineStr appendString:model.text];
        }

        NSMutableAttributedString *subAttributeText = [[NSMutableAttributedString alloc] initWithString:lineStr.copy attributes:@{NSForegroundColorAttributeName : UIColor.whiteColor, NSFontAttributeName: font}];
        
        for (NSString *key in rangeColorDic.allKeys) {
            GCServiceTipMessageModel *model = [rangeColorDic valueForKey:key];
            NSString *valueColor = model.color.length ? [NSString stringWithFormat:@"#%@",model.color] : model.linkType == GCSystemContentLinkType_None ? defColorStr : selColorStr;
            NSRange nowRange = NSRangeFromString(key);
            if (model.linkType == GCSystemContentLinkType_None) {
                [subAttributeText setAttributes:@{NSForegroundColorAttributeName : Color(valueColor), NSFontAttributeName: font} range:nowRange];
            } else {
                __weak typeof(self) weakself = self;
                [subAttributeText yy_setTextHighlightRange:nowRange color:Color(valueColor)  backgroundColor:nil tapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
                    if (weakself.tapLinkTypeAction) {
                        weakself.tapLinkTypeAction(model);
                    }
                }];
            }
        }
            
        [text insertString:lineStr atIndex:0];
        [attributeText insertAttributedString:subAttributeText atIndex:0];
        if (i != 0) {///段落间距16
            NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
            style.maximumLineHeight = 16;
            style.lineSpacing = 0.0;
            style.paragraphSpacingBefore = 0.0;
            NSMutableAttributedString *attributeTextRerurn = [[NSMutableAttributedString alloc] initWithString:@"\n\n" attributes:@{NSParagraphStyleAttributeName : style ,NSForegroundColorAttributeName : UIColor.whiteColor, NSFontAttributeName: font}];
            [attributeText insertAttributedString:attributeTextRerurn atIndex:0];
        }
    }
    if (text.length) {
        self.text = text;
    }

    return attributeText;
}


@end

/*
@implementation GCIntimacyTipMessageContent

- (NSMutableAttributedString *)makeAttribute {
    
    NSString *defColorStr = self.msgType == GCMessageType_System1000 ? @"#2F2F31" : @"#FFFFFF";
    NSString *selColorStr = self.msgType == GCMessageType_System1000 ? @"F53A67" : @"FFDF6F";
    
    UIFont *font = Fnt(10);
    
    NSMutableAttributedString *attributeText = [[NSMutableAttributedString alloc] init];
    NSMutableString *text = [[NSMutableString alloc] init];
    
    for (int i = 9; i<self.tipsArray.count; i++) {
        NSDictionary *adict = self.tipsArray[i];
        NSString *text = adict[@"text"] ?: @"";
        NSString *color = adict[@"color"] ?: @"#333333";
        
        NSMutableAttributedString *itemsAs = [AttributedStringCommon textAttributedString:text font:font textColor:Color(color] scale:NO];
        [attributeText appendAttributedString:itemsAs];
    }
    return attributeText;
}

@end
*/


@implementation GCSystem1000TipMessageContent

- (GCMessageType)msgType {
    return GCMessageType_System1000;
}

@end

@implementation GCServiceTipMessageModel

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"targetId" : @"id",
             @"linkType" : @"lt",
             @"color" : @"c",
    };
}


+ (instancetype)modelWithText:(NSString *)text linkType:(GCSystemContentLinkType)linkType color:(NSString *)colorStr targetId:(int64_t)targetId {
    GCServiceTipMessageModel *model = [GCServiceTipMessageModel new];
    model.text = text;
    model.linkType = linkType;
    model.color = colorStr.length ? colorStr : linkType == 0 ? @"FFFFFF" : @"FFDF6F";
    model.targetId = targetId;
    return model;
}

@end



#pragma mark - 已读消息


#pragma mark - 撤回消息


#pragma mark - 🌺🌺活动全服通知Content
@implementation GCActivityGlobalNoticeMessageContent

- (GCSystemContentType)type {
    return GCSystemContentType_ActivityGlobalNotice;
}

@end



@implementation GCMomentCardInfoMessageContent

- (QX9_GCCommomMomentModel_MY7 *)moment
{
    if (!_moment) {
        _moment =  [QX9_GCCommomMomentModel_MY7 yy_modelWithJSON:self.payload];
    }
    return _moment;
}

@end


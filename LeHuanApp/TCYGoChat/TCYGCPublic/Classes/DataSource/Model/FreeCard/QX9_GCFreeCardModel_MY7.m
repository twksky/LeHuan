//
//  QX9_GCFreeCardModel_MY7.m
//  AFBrowser
//
//  Created by Apple on 2024/1/4.
//

#import "QX9_GCFreeCardModel_MY7.h"
#import "GCDefines_Enum.h"

@implementation QX9_GCFreeCardModel_MY7


+ (nullable NSDictionary<NSString *, id> *)modelContainerPropertyGenericClass {
    return @{
        @"items" :[QX9_GCFreeCardItem_MY7 class],
    };
}


- (BOOL)isVideoFreeForUserId:(int64_t)userId
{
    BOOL flag = [self hasFreeVideoCard];
    if(!flag) return flag;
    
    if(self.videoCanNot && 
       self.videoCanNot.count >0 &&
       [self.videoCanNot containsObject:@(userId)]){
        return NO;
    }
    return YES;
}


- (BOOL)isVoiceFreeForUserId:(int64_t)userId
{
    BOOL flag = [self hasFreeVoiceCard];
    if(!flag) return flag;
    
    if(self.voiceCanNot &&
       self.voiceCanNot.count >0 &&
       [self.voiceCanNot containsObject:@(userId)]){
        return NO;
    }
    return YES;
}

// 是否有免费视频聊天卡
- (BOOL)hasFreeVideoCard
{
    QX9_GCFreeCardItem_MY7 *videoCard = nil;
    
    for (QX9_GCFreeCardItem_MY7 *card in self.items) {
        if (card.kind == GCKnapsackPropType_VideoCard) {
            videoCard = card;
            break;
        }
    }
    if (videoCard && videoCard.count >0) {
        return YES;
    }
    return NO;
}
// 是否有免费语音聊天卡
- (BOOL)hasFreeVoiceCard
{
    QX9_GCFreeCardItem_MY7 *voiceCard = nil;
    
    for (QX9_GCFreeCardItem_MY7 *card in self.items) {
        if (card.kind == GCKnapsackPropType_VoiceCard) {
            voiceCard = card;
            break;
        }
    }
    
    if (voiceCard && voiceCard.count >0) {
        return YES;
    }
    return NO;
}

// 是否有免费语音聊天卡
- (BOOL)hasFreeChatCard
{
    QX9_GCFreeCardItem_MY7 *chatCard = nil;
    for (QX9_GCFreeCardItem_MY7 *card in self.items) {
        if (card.kind == GCKnapsackPropType_ChatCard) {
            chatCard = card;
            break;
        }
    }
    if (chatCard && chatCard.count >0) {
        return YES;
    }
    return NO;
}


- (QX9_GCFreeCardItem_MY7 *)getFreeVideoCard
{
    QX9_GCFreeCardItem_MY7 *videoCard = nil;
    
    for (QX9_GCFreeCardItem_MY7 *card in self.items) {
        if (card.kind == GCKnapsackPropType_VideoCard) {
            videoCard = card;
            break;
        }
    }
    if (videoCard && videoCard.count >0) {
        return videoCard;
    }
    return nil;
}

- (QX9_GCFreeCardItem_MY7 *)getFreeChatCard
{
    QX9_GCFreeCardItem_MY7 *chatCard = nil;
    for (QX9_GCFreeCardItem_MY7 *card in self.items) {
        if (card.kind == GCKnapsackPropType_ChatCard) {
            chatCard = card;
            break;
        }
    }
    if (chatCard && chatCard.count >0) {
        return chatCard;
    }
    return nil;
}

@end


@implementation QX9_GCFreeCardItem_MY7



@end

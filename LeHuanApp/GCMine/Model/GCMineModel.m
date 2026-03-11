//
//  GCMineModel.m
//  LeHuanApp
//
//  Created by twksky on 2025/2/25.
//

#import "GCMineModel.h"

@implementation QX9_GCReqPublishVideoModelModel_MY7

@end

@implementation QX9_GCVideoShowModel_MY7

@end

@implementation QX9_GCMineVoiceSignStatusModel_MY7

@end

@implementation QX9_GCEditInfoItemModel_MY7

@end

@implementation QX9_GCEditInfoPickerviewModel_MY7

@end

@implementation GCVideoRecommendModel
+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"url" : @"video",
    };
}

+ (NSArray<NSString *> *)modelPropertyBlacklist {
    return @[@"isUpdateSuccess",@"browserItem"];
}

- (AFBrowserVideoItem *)browserItem {
    if (!_browserItem) {
        _browserItem = [AFBrowserVideoItem itemWithVideo:self.url coverImage:self.cover duration:self.duration width:self.width height:self.height];
        _browserItem.loop = YES;
        _browserItem.videoControlEnable = NO;
        _browserItem.playBtnEnable = NO;
        _browserItem.backgroundColor = UIColor.blackColor;
        _browserItem.muteOption = AFPlayerMuteOptionAlways;
        _browserItem.coverContentMode = UIViewContentModeScaleAspectFill;
        if (self.clipStyle == GCVideoClipStyleScaleAspectFill) {
            _browserItem.videoContentScale = 1;
        } else {
            _browserItem.videoGravity = AVLayerVideoGravityResizeAspect;
        }
    }
    return _browserItem;
}

@end


@implementation GCRecommendApplyModel

+ (NSArray<NSString *> *)modelPropertyBlacklist {
    return @[@"isUpdateSuccess"];
}

@end

@implementation QX9_GCAlbumPhotoModel_MY7
+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"albumId" : @"id",};
}

@end

@implementation QX9_GCPhotoListModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"list" : [QX9_GCAlbumPhotoModel_MY7 class],
    };
}

@end

@implementation QX9_GCMineCellStyleItem_MY7


- (CGFloat)userInfoCellH
{
   
    CGFloat topOffsetY = 30 + StatusBar_H;
    CGFloat imgH = 60;
    CGFloat img_nick_y = 10;
    CGFloat nickNameH = 15;
    CGFloat nick_sign_y = 10;
    CGFloat signViewH = 20;
    
    CGFloat sign_copy_y = 10;
    CGFloat copyH = 14;
    CGFloat bottomY = 10;
    CGFloat containerViewH = topOffsetY  + imgH +img_nick_y+nickNameH+nick_sign_y+signViewH+sign_copy_y+copyH+bottomY;
    
    return containerViewH;
}

- (CGFloat)numbersViewH
{
    CGFloat topY = 5;
    CGFloat itemH = 35;
    CGFloat bottomY = 10;
    CGFloat containerH = topY + itemH + bottomY;
    return containerH;
}

- (CGFloat)rechargeShareH
{
    /*CGFloat topY = 10;
    float rate = 0.38;
    CGFloat titleW = (Screen_W - 15*4)/2.0f;
    CGFloat titleH = titleW * rate;
    return topY + titleH + 20;*/
    CGFloat offsetX = 14;
    CGFloat containerW = Screen_W - offsetX*2;
    CGFloat topY = 10;
    CGFloat bottomY = 5;
    
    CGFloat containerH = containerW * 0.23;
    CGFloat height = topY + containerH + bottomY;
    return height;
}


- (CGFloat)firstOpH
{
    
    CGFloat topY = 5;
    
    CGFloat topLabelY = 0;
    CGFloat labelH = 0;
    
    CGFloat img_topY = 11;
    CGFloat imageH = 36;
    CGFloat titleH = 14;
    CGFloat title_bottomY = 20;
   // CGFloat offsetX = 14;
    
    CGFloat spaceH = 10;
    CGFloat containerH = topLabelY+labelH+ img_topY + imageH + titleH+title_bottomY + spaceH;
    
    
    CGFloat height = topY + containerH;
    return height;
}


- (CGFloat)collectionItemHeight
{
    CGFloat topY = 15;
    CGFloat imgH = 25;
    CGFloat img_titleY = 7;
    CGFloat titleH = 12;
    CGFloat bottomY = 10;
    
    CGFloat height = topY + imgH + img_titleY + titleH +bottomY;
    
    return height;
}

- (CGFloat)cellHeight
{
    CGFloat height = 0;
    switch(self.style){
        case GCMineCellStyle_UserInfo:
        {
            height = [self userInfoCellH];
        }
            break;
        case GCMineCellStyle_Numbers:
        {
            height = [self numbersViewH];
        }
            break;
        case GCMineCellStyle_RechareShare:
        {
            height = [self rechargeShareH];
        }
            break;
        case GCMineCellStyle_FirstOperaion:
        {
            height = [self firstOpH];
        }
            
            break;
        case GCMineCellStyle_Banner:
        {
            height = 96 + 15;
        }break;
        case GCMineCellStyle_Sign:
        {
            height = 148 + 15;
        }
            break;
            
        case GCMineCellStyle_SecondTitle:{
            height = 30;
        }
            break;
        case GCMineCellStyle_SecondOperation:
    
        {
            
            return 54;
        }
            break;
        default:
            break;
    }
    
    return  self.hiddenCell? 0 : height;
}

@end

@implementation QX9_GCMineOperationItem_MY7

@end

@implementation QX9_GCMyPageModel_MY7



@end

@implementation QX9_GCVisitMeInfo_MY7



@end

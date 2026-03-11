//
//  GCVideoRecommendModel.m
//  Pods
//
//  Created by HuanZheng on 2022/7/9.
//

#import "GCVideoRecommendModel.h"
#import <GCPublic/GCPublic.h>

@implementation GCRecommendVideoInfo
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

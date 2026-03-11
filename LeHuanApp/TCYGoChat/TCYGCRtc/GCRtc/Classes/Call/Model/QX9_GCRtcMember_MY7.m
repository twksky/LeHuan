//
//  GCRtcMember.m
//  GCRtc
//
//  Created by alfie on 2022/2/23.
//

#import "QX9_GCRtcMember_MY7.h"
//#import <AFBrowser/AFBrowserItem.h>

@implementation QX9_GCRtcMember_MY7

- (instancetype)init {
    if (self = [super init]) {
        _microphoneEnable = YES;
        _cameraEnable = YES;
    }
    return self;
}


- (AFBrowserVideoItem *)browserItem {
    
    if(!_user.videoLink && _user.videoLink.length <= 0){
        return nil;
    }
    
    if (!_browserItem) {
        _browserItem = [AFBrowserVideoItem itemWithVideo:self.user.videoLink coverImage:self.user.videoPhoto duration:0 width:0 height:0];
        _browserItem.loop = YES;
        _browserItem.videoControlEnable = NO;
        _browserItem.playBtnEnable = NO;
        _browserItem.backgroundColor = UIColor.blackColor;
        _browserItem.muteOption = AFPlayerMuteOptionAlways;
        _browserItem.coverContentMode = UIViewContentModeScaleAspectFill;
        _browserItem.videoGravity = AVLayerVideoGravityResizeAspectFill;
    }
    return _browserItem;
}

@end

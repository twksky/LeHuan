//
//  GCMomentInteracViewModel.m
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/19.
//

#import "TCYGCMomentInteracViewModel.h"

@interface TCYGCMomentInteracViewModel () {
    NSString *_imgName;
}

@end

@implementation TCYGCMomentInteracViewModel

#pragma mark - Setter && Getter

- (void)setType:(GCMomentInteractType)type {
    _type = type;
    switch (type) {
        case GCMomentInteractTypePraise:
            _imgName = @"moment_icon_praise";
            _normalTextColor = @"#B6B7BA";
            _highlightTextColor = @"F53A67";
            break;
        case GCMomentInteractTypeComment:
            _imgName = @"moment_icon_comment";
            _normalTextColor = @"#B6B7BA";
            _highlightTextColor = @"F53A67";
            break;
        case GCMomentInteractTypeForward:
            _imgName = @"moment_icon_forward";
            _normalTextColor = @"#B6B7BA";
            _highlightTextColor = @"F53A67";
            break;
        case GCMomentInteractTypePreviewPraise:
            _imgName = @"moment_icon_preview_praise";
            _normalTextColor = @"#FFFFFF";
            _highlightTextColor = @"F53A67";
            break;
        case GCMomentInteractTypePreviewForward:
            _imgName = @"moment_icon_preview_forward";
            _normalTextColor = @"#FFFFFF";
            _highlightTextColor = @"F53A67";
            break;
        default:
            break;
    }
}

- (void)setIsHighlight:(BOOL)isHighlight {
    _isHighlight = isHighlight;
    if (self.type == GCMomentInteractTypePraise) {
        _imgName = isHighlight ? @"moment_icon_already_praise" : @"moment_icon_praise";
    } else if (self.type == GCMomentInteractTypePreviewPraise) {
        _imgName = isHighlight ? @"moment_icon_already_praise" : @"moment_icon_preview_praise";
    }
}

- (NSString *)imageName {
    return _imgName;
}

@end

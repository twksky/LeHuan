//
//  GCIMForwardAlertViewModel.m
//  Pods
//
//  Created by HuanZheng on 2022/2/23.
//

#import "QX9_GCIMForwardAlertViewModel_MY7.h"
#import "NSString+Extension.h"
#import "NSString+YYAdd.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCIMForwardAlertViewModel_MY7

/// 图片显示大小
- (CGSize)photoSizeForShow {
    
    CGFloat radio = 1;
    if (self.contentModel.contentType == GCIMForwardContentTypePhoto) {
        radio = self.contentModel.photo.width * 1.0 / self.contentModel.photo.height;
    } else if (self.contentModel.contentType == GCIMForwardContentTypeVideo) {
        radio = self.contentModel.video.width * 1.0 / self.contentModel.video.height;
    }
    if (radio > 1) {
        return CGSizeMake(150, 150 / radio);
    } else if (radio < 1) {
        return CGSizeMake(150 * radio, 150);
    } else {
        return CGSizeMake(150, 150);
    }
}

/// 计算弹窗大小
- (CGSize)contentSize {
    CGFloat height = 200;
    if (self.contentModel.contentType == GCIMForwardContentTypeText) {
        CGFloat textHeight = [self.contentModel.text heightForFont:GCFont_Regular(14) width:188];
        height += textHeight;
    } else {
        CGSize size = [self photoSizeForShow];
        height += size.height;
    }
    return CGSizeMake(240, height);
}

/// 弹窗图片路径
- (NSString *)imageUrl {
    NSString *ret = @"";
    if (self.contentModel.contentType == GCIMForwardContentTypePhoto) {
        ret = [self.contentModel.photo.src gc_imageUrlWithQuality:20];
    } else if (self.contentModel.contentType == GCIMForwardContentTypeVideo) {
        ret = [self.contentModel.video.cover gc_imageUrlWithQuality:20];
    }
    return ret;
}

#pragma mark - Getter
- (NSString *)avatarUrl {
    return [_avatarUrl gc_imageUrlWithQuality:20];
}

@end

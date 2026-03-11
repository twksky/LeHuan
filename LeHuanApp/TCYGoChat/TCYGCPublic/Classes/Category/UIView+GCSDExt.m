//
//  UIView+GCSDExt.m
//  GCPublic
//
//  Created by xqh on 2022/5/13.
//

#import "UIView+GCSDExt.h"
#import <objc/runtime.h>
#import <SDWebImage/SDWebImage.h>
#import "NSObject+GCSwizzle.h"
#if __has_include(<GCPublic/GCModuleService.h>)
#import <GCPublic/GCModuleService.h>
#else
#import "GCModuleService.h"
#endif

@implementation UIView (GCSDExt)

+ (void)load {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wundeclared-selector"
    
    BOOL respondToSelector = [UIView instancesRespondToSelector:@selector(sd_internalSetImageWithURL:placeholderImage:options:context:setImageBlock:progress:completed:)];
    if (respondToSelector) {
        // 兼容SDWebImage 最新版本 5.0.6
        [self gc_swizzleInstanceMethodWithOriginSel:@selector(sd_internalSetImageWithURL:placeholderImage:options:context:setImageBlock:progress:completed:)
                                        swizzledSel:@selector(gc_sd_internalSetImageWithURL:placeholderImage:options:context:setImageBlock:progress:completed:)];
    }
#pragma clang diagnostic pop
}


- (void)gc_sd_internalSetImageWithURL:(nullable NSURL *)url
                     placeholderImage:(nullable UIImage *)placeholder
                              options:(SDWebImageOptions)options
                              context:(nullable SDWebImageContext *)context
                        setImageBlock:(nullable SDSetImageBlock)setImageBlock
                             progress:(nullable SDImageLoaderProgressBlock)progressBlock
                            completed:(nullable SDInternalCompletionBlock)completedBlock {
    
    id replaceCompletedBlock = ^(UIImage * _Nullable image, NSData * _Nullable data, NSError * _Nullable error, SDImageCacheType cacheType, BOOL finished, NSURL * _Nullable imageURL) {
        if (completedBlock) {
            if (error && ([error.userInfo.allKeys containsObject:SDWebImageErrorDownloadStatusCodeKey] && [[error.userInfo valueForKey:SDWebImageErrorDownloadStatusCodeKey] integerValue] == 404)) {
                image = [GCModuleService imageNamed:@"placeholderImage_failed"];
                [SDImageCache.sharedImageCache storeImage:image forKey:url.absoluteString completion:nil];
            }
            completedBlock(image, data, error, cacheType, finished, imageURL);
        }
    };
    [self gc_sd_internalSetImageWithURL:url placeholderImage:placeholder options:options context:context setImageBlock:setImageBlock progress:progressBlock completed:replaceCompletedBlock];
    
}

@end


#pragma mark -

@implementation UIImageView (GCSDExt)

+ (void)load {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wundeclared-selector"
    
    BOOL respondToSelector = [UIImageView instancesRespondToSelector:@selector(sd_internalSetImageWithURL:placeholderImage:options:context:setImageBlock:progress:completed:)];
    if (respondToSelector) {
        // 兼容SDWebImage 最新版本 5.0.6
        [self gc_swizzleInstanceMethodWithOriginSel:@selector(sd_internalSetImageWithURL:placeholderImage:options:context:setImageBlock:progress:completed:)
                                        swizzledSel:@selector(gc_imgV_sd_internalSetImageWithURL:placeholderImage:options:context:setImageBlock:progress:completed:)];
    }
#pragma clang diagnostic pop
}


- (void)gc_imgV_sd_internalSetImageWithURL:(nullable NSURL *)url
                          placeholderImage:(nullable UIImage *)placeholder
                                   options:(SDWebImageOptions)options
                                   context:(nullable SDWebImageContext *)context
                             setImageBlock:(nullable SDSetImageBlock)setImageBlock
                                  progress:(nullable SDImageLoaderProgressBlock)progressBlock
                                 completed:(nullable SDInternalCompletionBlock)completedBlock {
    
    __weak typeof(self) weafSelf = self;
    id replaceCompletedBlock = ^(UIImage * _Nullable image, NSData * _Nullable data, NSError * _Nullable error, SDImageCacheType cacheType, BOOL finished, NSURL * _Nullable imageURL) {
        if (completedBlock) {
            if (error) {
                if ([error.userInfo.allKeys containsObject:SDWebImageErrorDownloadStatusCodeKey] && [[error.userInfo valueForKey:SDWebImageErrorDownloadStatusCodeKey] integerValue] == 404) {
                    weafSelf.image = [GCModuleService imageNamed:@"placeholderImage_failed"];
                    [SDImageCache.sharedImageCache storeImage:weafSelf.image forKey:url.absoluteString completion:nil];
                }
            }
            completedBlock(weafSelf.image, data, error, cacheType, finished, imageURL);
        }
    };
    [self gc_imgV_sd_internalSetImageWithURL:url placeholderImage:placeholder options:options context:context setImageBlock:setImageBlock progress:progressBlock completed:replaceCompletedBlock];
}



@end

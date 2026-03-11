//
//  NSObject+GCSwizzle.m
//  LeHuanApp
//
//  Created by twksky on 2025/2/20.
//

#import "NSObject+GCSwizzle.h"
#import <objc/runtime.h>

@implementation NSObject (GCSwizzle)

+ (void)gc_swizzleClassMethodWithOriginSel:(SEL)oriSel swizzledSel:(SEL)swiSel {
    Class cls = object_getClass(self);
    
    Method originAddObserverMethod = class_getClassMethod(cls, oriSel);
    Method swizzledAddObserverMethod = class_getClassMethod(cls, swiSel);
    
    [self swizzleMethodWithOriginSel:oriSel oriMethod:originAddObserverMethod swizzledSel:swiSel swizzledMethod:swizzledAddObserverMethod class:cls];
}

+ (void)gc_swizzleInstanceMethodWithOriginSel:(SEL)oriSel swizzledSel:(SEL)swiSel {
    Method originAddObserverMethod = class_getInstanceMethod(self, oriSel);
    Method swizzledAddObserverMethod = class_getInstanceMethod(self, swiSel);
    
    [self swizzleMethodWithOriginSel:oriSel oriMethod:originAddObserverMethod swizzledSel:swiSel swizzledMethod:swizzledAddObserverMethod class:self];
}

+ (void)swizzleMethodWithOriginSel:(SEL)oriSel
                         oriMethod:(Method)oriMethod
                       swizzledSel:(SEL)swizzledSel
                    swizzledMethod:(Method)swizzledMethod
                             class:(Class)cls {
    BOOL didAddMethod = class_addMethod(cls, oriSel, method_getImplementation(swizzledMethod), method_getTypeEncoding(swizzledMethod));
    
    if (didAddMethod) {
        class_replaceMethod(cls, swizzledSel, method_getImplementation(oriMethod), method_getTypeEncoding(oriMethod));
    } else {
        method_exchangeImplementations(oriMethod, swizzledMethod);
    }
}

@end

@implementation UIView (LHExt)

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
                image = [UIImage imageNamed:@"placeholderImage_failed"];
                [SDImageCache.sharedImageCache storeImage:image forKey:url.absoluteString completion:nil];
            }
            completedBlock(image, data, error, cacheType, finished, imageURL);
        }
    };
    [self gc_sd_internalSetImageWithURL:url placeholderImage:placeholder options:options context:context setImageBlock:setImageBlock progress:progressBlock completed:replaceCompletedBlock];
    
}

@end


#pragma mark -

@implementation UIImageView (LHExt)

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
                    weafSelf.image = [UIImage imageNamed:@"placeholderImage_failed"];
                    [SDImageCache.sharedImageCache storeImage:weafSelf.image forKey:url.absoluteString completion:nil];
                }
            }
            completedBlock(weafSelf.image, data, error, cacheType, finished, imageURL);
        }
    };
    [self gc_imgV_sd_internalSetImageWithURL:url placeholderImage:placeholder options:options context:context setImageBlock:setImageBlock progress:progressBlock completed:replaceCompletedBlock];
}



@end

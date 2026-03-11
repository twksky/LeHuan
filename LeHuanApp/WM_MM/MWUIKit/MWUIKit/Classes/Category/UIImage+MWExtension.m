//
//  UIImage+Ext.m
//  GCPublic
//
//  Created by xqh on 2022/1/18.
//

#import "UIImage+MWExtension.h"
#import "UIBezierPath+MWExtension.h"
#import "NSArray+MWExtension.h"

@implementation UIImage (MWExtension)

- (BOOL)mwui_opaque {
    CGImageAlphaInfo alphaInfo = CGImageGetAlphaInfo(self.CGImage);
    BOOL opaque = alphaInfo == kCGImageAlphaNoneSkipLast
    || alphaInfo == kCGImageAlphaNoneSkipFirst
    || alphaInfo == kCGImageAlphaNone;
    return opaque;
}


+ (UIImage *)mwui_imageWithGradientColors:(NSArray<UIColor *> *)colors type:(MWUIImageGradientType)type locations:(NSArray<NSNumber *> *)locations size:(CGSize)size cornerRadiusArray:(NSArray<NSNumber *> *)cornerRadius {
//    size = CGSizeFlatted(size);
//    CGContextInspectSize(size);
    locations = locations ?: @[@0, @1];
    NSAssert(type != MWUIImageGradientTypeRadial || (type == MWUIImageGradientTypeRadial && locations.count == 2), @"UIImage (MWUI)", @"MWUIImageGradientTypeRadial 只能与2个 location 搭配使用，目前 locations 为 %@ 个", @(locations.count));
    return [UIImage mwui_imageWithSize:size opaque:NO scale:0 actions:^(CGContextRef  _Nonnull contextRef) {
        if (cornerRadius) {
            UIBezierPath *path = [UIBezierPath mwui_bezierPathWithRoundedRect:CGRectMake(0, 0, size.width, size.height) cornerRadiusArray:cornerRadius lineWidth:0];
            [path addClip];
        }
        
        // 这里不用 CAGradientLayer 来渲染，因为发现实际效果会产生一些色差，暂不清楚为什么，所以只能用 Core Graphic 渲染
        CGColorSpaceRef spaceRef = CGColorSpaceCreateDeviceRGB();
        CGFloat cLocations[locations.count];
        for (NSInteger i = 0; i < locations.count; i++) {
            cLocations[i] = locations[i].doubleValue;
        }

        CGGradientRef gradient = CGGradientCreateWithColors(spaceRef, (CFArrayRef)[colors mwui_mapWithBlock:^id _Nonnull(UIColor * _Nonnull item) {
            return (id)item.CGColor;
        }], cLocations);
        if (type == MWUIImageGradientTypeRadial) {
            CGFloat minSize = MIN(size.width, size.height);
            CGFloat radius = minSize / 2;
            CGFloat horizontalRatio = size.width / minSize;
            CGFloat verticalRatio = size.height / minSize;
            // 缩放是为了让渐变的圆形可以按照 size 变成椭圆的
            CGContextTranslateCTM(contextRef, -(horizontalRatio - 1) * size.width / 2, -(verticalRatio - 1) * size.height / 2);
            CGContextScaleCTM(contextRef, horizontalRatio, verticalRatio);
            CGContextDrawRadialGradient(contextRef,
                                        gradient,
                                        CGPointMake(size.width / 2, size.height / 2),
                                        0,
                                        CGPointMake(size.width / 2, size.height / 2),
                                        radius,
                                        kCGGradientDrawsBeforeStartLocation);
        } else {
            CGPoint startPoint = CGPointZero;
            CGPoint endPoint = CGPointZero;
            if (type == MWUIImageGradientTypeHorizontal) {
                startPoint = CGPointMake(0, 0);
                endPoint = CGPointMake(size.width, 0);
            } else if(type == MWUIImageGradientTypeVertical) {
                startPoint = CGPointMake(0, 0);
                endPoint = CGPointMake(0, size.height);
            }else if (type == MWUIImageGradientTypeTopLeftToBottomRight){
                startPoint = CGPointMake(0, 0);
                endPoint = CGPointMake(size.width, size.height);
            }else if (type == MWUIImageGradientTypeTopRightToBottomLeft){
                startPoint = CGPointMake(size.width, 0);
                endPoint = CGPointMake(0, size.height);
            }
            CGContextDrawLinearGradient(contextRef, gradient, startPoint, endPoint, kCGGradientDrawsBeforeStartLocation);
        }
        CGColorSpaceRelease(spaceRef);
        CGGradientRelease(gradient);
    }];
}

+ (UIImage *)mwui_imageWithSize:(CGSize)size opaque:(BOOL)opaque scale:(CGFloat)scale actions:(void (^)(CGContextRef contextRef))actionBlock {
    if (!actionBlock || (size.width <= 0 || size.height <= 0)) {
        return nil;
    }
    if (@available(iOS 10.0, *)) { /// 先用@available
        UIGraphicsImageRendererFormat *format = [[UIGraphicsImageRendererFormat alloc] init];
        format.scale = scale;
        format.opaque = opaque;
        UIGraphicsImageRenderer *render = [[UIGraphicsImageRenderer alloc] initWithSize:size format:format];
        UIImage *imageOut = [render imageWithActions:^(UIGraphicsImageRendererContext * _Nonnull rendererContext) {
            CGContextRef context = rendererContext.CGContext;
            
            actionBlock(context);
        }];
        return imageOut;
    } else {
        // Fallback on earlier versions
        UIGraphicsBeginImageContextWithOptions(size, NO, scale);
        CGContextRef context = UIGraphicsGetCurrentContext();
        if (!context) return nil;
        actionBlock(context);
        UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
        return image;

    }
}

- (UIImage *)mwui_imageWithBorderColor:(UIColor *)borderColor borderWidth:(CGFloat)borderWidth cornerRadius:(CGFloat)cornerRadius dashedLengths:(const CGFloat *)dashedLengths {
    if (!borderColor || !borderWidth) {
        return self;
    }
    
    UIBezierPath *path;
    CGRect rect = CGRectInset(CGRectMake(0, 0, self.size.width, self.size.height), borderWidth / 2, borderWidth / 2);// 调整rect，从而保证绘制描边时像素对齐
    if (cornerRadius > 0) {
        path = [UIBezierPath bezierPathWithRoundedRect:rect cornerRadius:cornerRadius];
    } else {
        path = [UIBezierPath bezierPathWithRect:rect];
    }
    
    path.lineWidth = borderWidth;
    if (dashedLengths) {
        [path setLineDash:dashedLengths count:2 phase:0];
    }
    return [self mwui_imageWithBorderColor:borderColor path:path];
}

- (UIImage *)mwui_imageWithBorderColor:(UIColor *)borderColor borderWidth:(CGFloat)borderWidth cornerRadius:(CGFloat)cornerRadius {
    return [self mwui_imageWithBorderColor:borderColor borderWidth:borderWidth cornerRadius:cornerRadius dashedLengths:0];
}

- (UIImage *)mwui_imageWithBorderColor:(UIColor *)borderColor path:(UIBezierPath *)path {
    if (!borderColor) {
        return self;
    }
    
    return [UIImage mwui_imageWithSize:self.size opaque:self.mwui_opaque scale:self.scale actions:^(CGContextRef contextRef) {
        [self drawInRect:CGRectMake(0, 0, self.size.width, self.size.height)];
        CGContextSetStrokeColorWithColor(contextRef, borderColor.CGColor);
        [path stroke];
    }];
}

/**
 *  图片旋转
 */
+ (UIImage *)mwui_rotateImage:(UIImage *)image withOrientation:(UIImageOrientation)orientation
{
    long double rotate = 0.0;
    CGRect rect;
    float translateX = 0;
    float translateY = 0;
    float scaleX = 1.0;
    float scaleY = 1.0;
    
    switch (orientation)
    {
        case UIImageOrientationLeft:
            rotate = M_PI_2;
            rect = CGRectMake(0, 0, image.size.height, image.size.width);
            translateX = 0;
            translateY = -rect.size.width;
            scaleY = rect.size.width/rect.size.height;
            scaleX = rect.size.height/rect.size.width;
            break;
        case UIImageOrientationRight:
            rotate = 3 * M_PI_2;
            rect = CGRectMake(0, 0, image.size.height, image.size.width);
            translateX = -rect.size.height;
            translateY = 0;
            scaleY = rect.size.width/rect.size.height;
            scaleX = rect.size.height/rect.size.width;
            break;
        case UIImageOrientationDown:
            rotate = M_PI;
            rect = CGRectMake(0, 0, image.size.width, image.size.height);
            translateX = -rect.size.width;
            translateY = -rect.size.height;
            break;
        default:
            rotate = 0.0;
            rect = CGRectMake(0, 0, image.size.width, image.size.height);
            translateX = 0;
            translateY = 0;
            break;
    }
    
    UIGraphicsBeginImageContext(rect.size);
    CGContextRef context = UIGraphicsGetCurrentContext();
    //做CTM变换
    CGContextTranslateCTM(context, 0.0, rect.size.height);
    CGContextScaleCTM(context, 1.0, -1.0);
    CGContextRotateCTM(context, rotate);
    CGContextTranslateCTM(context, translateX, translateY);
    
    CGContextScaleCTM(context, scaleX, scaleY);
    //绘制图片
    CGContextDrawImage(context, CGRectMake(0, 0, rect.size.width, rect.size.height), image.CGImage);
    
    UIImage *newPic = UIGraphicsGetImageFromCurrentImageContext();
    
    return newPic;
}


//MARK: 根据颜色创建图片
+ (UIImage *)mwui_imageWithColor:(UIColor *)color size:(CGSize)size {
    CGRect rect = CGRectMake(0, 0, size.width, size.height);
    UIGraphicsBeginImageContext(rect.size);
    CGContextRef context = UIGraphicsGetCurrentContext();
    CGContextSetFillColorWithColor(context, [color CGColor]);
    CGContextFillRect(context, rect);
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    
    return image;
}

+ (UIImage *)mwui_imageWithColor:(UIColor *)color size:(CGSize)size cornerRadius:(NSArray *)corners {
    
    
    return [UIImage mwui_imageWithSize:size opaque:NO scale:0 actions:^(CGContextRef  _Nonnull contextRef) {
        if (corners) {
            UIBezierPath *path = [UIBezierPath mwui_bezierPathWithRoundedRect:CGRectMake(0, 0, size.width, size.height) cornerRadiusArray:corners lineWidth:0];
            [path addClip];
        }
        CGRect rect = CGRectMake(0, 0, size.width, size.height);
        CGContextSetFillColorWithColor(contextRef, [color CGColor]);
        CGContextFillRect(contextRef, rect);
    }];
}


- (NSData *)compressQualityWithMaxLength:(NSInteger)maxLength  {
    // Compress by quality
      CGFloat compression = 1;
      NSData *data = UIImageJPEGRepresentation(self, compression);
      //NSLog(@"Before compressing quality, image size = %ld KB",data.length/1024);
      if (data.length < maxLength) return data;
      
      CGFloat max = 1;
      CGFloat min = 0;
      for (int i = 0; i < 6; ++i) {
          compression = (max + min) / 2;
          data = UIImageJPEGRepresentation(self, compression);
          //LHLog(@"Compression = %.1f", compression);
          //LHLog(@"In compressing quality loop, image size = %ld KB", data.length / 1024);
          if (data.length < maxLength * 0.9) {
              min = compression;
          } else if (data.length > maxLength) {
              max = compression;
          } else {
              break;
          }
      }
      //LHLog(@"After compressing quality, image size = %ld KB", data.length / 1024);
      if (data.length < maxLength) return data;
      UIImage *resultImage = [UIImage imageWithData:data];
      // Compress by size
      NSUInteger lastDataLength = 0;
      while (data.length > maxLength && data.length != lastDataLength) {
          lastDataLength = data.length;
          CGFloat ratio = (CGFloat)maxLength / data.length;
          //LHLog(@"Ratio = %.1f", ratio);
          CGSize size = CGSizeMake((NSUInteger)(resultImage.size.width * sqrtf(ratio)),
                                   (NSUInteger)(resultImage.size.height * sqrtf(ratio))); // Use NSUInteger to prevent white blank
          UIGraphicsBeginImageContext(size);
          [resultImage drawInRect:CGRectMake(0, 0, size.width, size.height)];
          resultImage = UIGraphicsGetImageFromCurrentImageContext();
          UIGraphicsEndImageContext();
          data = UIImageJPEGRepresentation(resultImage, compression);
          //LHLog(@"In compressing size loop, image size = %ld KB", data.length / 1024);
      }
      //LHLog(@"After compressing size loop, image size = %ld KB", data.length / 1024);
      return data;
}


- (UIImage *)mwui_imageWithColor:(UIColor *)color {
    CGRect imageRect = CGRectMake(0, 0, self.size.width, self.size.height);
    UIGraphicsBeginImageContextWithOptions(self.size, NO, self.scale);
    CGContextRef context = UIGraphicsGetCurrentContext();
    CGContextTranslateCTM(context, 0, self.size.height);
    CGContextScaleCTM(context, 1.0, -1.0);
    CGContextSetBlendMode(context, kCGBlendModeNormal);
    CGContextSetFillColorWithColor(context, color.CGColor);
    CGContextSetStrokeColorWithColor(context, color.CGColor);
    CGContextFillRect(context, imageRect);
    UIImage *newImage = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return newImage;

}


@end

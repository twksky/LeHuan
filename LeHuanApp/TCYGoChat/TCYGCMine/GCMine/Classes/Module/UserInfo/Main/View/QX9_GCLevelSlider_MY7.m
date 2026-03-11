//
//  GCLevelSlider.m
//  GCMine
//
//  Created by Yufei on 2022/1/27.
//

#import "QX9_GCLevelSlider_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCLevelSlider_MY7 ()

@property (nonatomic, strong) UIView * leftV;
@property (nonatomic, strong) UIView * rightV;
//背景
@property (nonatomic, strong) UIView * bgV;
//进度条
@property (nonatomic, strong) UIImageView * valueV;


        

@end

@implementation QX9_GCLevelSlider_MY7

#pragma mark- init
- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupView];
    }
    return self;
}

- (instancetype)init {
    if (self = [super init]) {
        [self setupView];
    }
    return self;
}

- (void)setLeftV:(UIView *)leftV rightV:(UIView *)rightV {
    _leftV = leftV;
    if (_leftV) {
        [self addSubview:_leftV];
        [_leftV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(0);
            make.centerY.equalTo(self.bgV);
        }];
    }

    _rightV = rightV;
    if (_rightV) {
        [self addSubview:_rightV];
        [_rightV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.offset(0);
            make.centerY.equalTo(self.bgV);
        }];
    }

    [self.bgV mas_remakeConstraints:^(MASConstraintMaker *make) {
        if (_leftV) {
            make.left.equalTo(self.leftV.mas_right).offset(-5);
        } else {
            make.left.offset(0);
        }
        if (_leftV) {
            make.right.equalTo(self.rightV.mas_left).offset(10);
        } else {
            make.right.offset(0);
        }
        make.bottom.offset(0);
        make.height.offset(8);
    }];
}

/// 设置显示进度 0-1
/// @param value 进度值
- (void)setValue:(CGFloat)value {
    if (isnan(value) || isinf(value)) {
        value = 0;
    }
    if (value < 0) {
        value = 0;
    }
    if (value > 1) {
        value = 1;
    }
    [self.valueV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.bottom.height.equalTo(self.bgV);
        make.width.equalTo(self.bgV.mas_width).multipliedBy(value);
    }];
}



/// 设置渐变进度颜色
/// @param colorArr 颜色
/// @param localArr 位置
- (void)setValueColorArr:(NSArray *)colorArr localArr:(NSArray *)localArr {
    if (colorArr.count == localArr.count) {
       UIImage * bgImg = [self createImageSize:CGSizeMake(10, 10) gradientColors:colorArr percentage:localArr];
        self.valueV.image = bgImg;
    }
    
}

#pragma mark- UI
//初始化视图
- (void)setupView {
    //view add
    [self addSubview:self.bgV];
    [self.bgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.offset(0);
        make.bottom.offset(0);
        make.height.offset(8);
    }];
    
    [self addSubview:self.valueV];
    [self.valueV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.bottom.height.equalTo(self.bgV);
    }];
}

// 创建一张渐变色图片
- (UIImage *)createImageSize:(CGSize)imageSize gradientColors:(NSArray *)colors percentage:(NSArray *)percents {
    
    NSAssert(percents.count <= 5, @"输入颜色数量过多，如果需求数量过大，请修改locations[]数组的个数");
    
    NSMutableArray *ar = [NSMutableArray array];
    for(UIColor *c in colors) {
        [ar addObject:(id)c.CGColor];
    }
    
    //    NSUInteger capacity = percents.count;
    //    CGFloat locations[capacity];
    CGFloat locations[5];
    for (int i = 0; i < percents.count; i++) {
        locations[i] = [percents[i] floatValue];
    }
    
    UIGraphicsBeginImageContextWithOptions(imageSize, YES, 1);
    CGContextRef context = UIGraphicsGetCurrentContext();
    CGContextSaveGState(context);
    CGColorSpaceRef colorSpace = CGColorGetColorSpace([[colors lastObject] CGColor]);
    CGGradientRef gradient = CGGradientCreateWithColors(colorSpace, (CFArrayRef)ar, locations);
    CGPoint start;
    CGPoint end;
   
    start = CGPointMake(0.0, imageSize.height/2);
    end = CGPointMake(imageSize.width, imageSize.height/2);
    
    CGContextDrawLinearGradient(context, gradient, start, end, kCGGradientDrawsBeforeStartLocation | kCGGradientDrawsAfterEndLocation);
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    CGGradientRelease(gradient);
    CGContextRestoreGState(context);
    CGColorSpaceRelease(colorSpace);
    UIGraphicsEndImageContext();
    return image;
}

#pragma mark- Event

#pragma mark- Getting
- (UIView *)bgV {
   if (!_bgV) {
       _bgV = [[UIView alloc] init];
       _bgV.backgroundColor = GCColorFromStringA(@"#532A2A", 0.1);
       _bgV.layer.cornerRadius = 4;
       _bgV.clipsToBounds = YES;
   }
   return _bgV;
}
       

- (UIImageView *)valueV {
   if (!_valueV) {
       _valueV = [[UIImageView alloc] init];
       _valueV.contentMode = UIViewContentModeScaleToFill;
       _valueV.layer.cornerRadius = 4;
       _valueV.clipsToBounds = YES;
       
   }
   return _valueV;
}


@end


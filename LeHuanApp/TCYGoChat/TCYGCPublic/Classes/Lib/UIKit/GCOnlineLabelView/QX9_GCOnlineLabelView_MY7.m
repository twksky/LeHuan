//
//  GCOnlineLabelView.m
//  AFBrowser
//
//  Created by Apple on 2023/4/23.
//

#import "QX9_GCOnlineLabelView_MY7.h"
#import "UIView+Geometry.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCOnlineLabelView_MY7()
@property (nonatomic, strong)UIView *dotImg;
@property (nonatomic, strong)UILabel *titleLb;


@property (nonatomic, assign)CGFloat font;
@property (nonatomic, assign)CGFloat realH;
@property (nonatomic, assign)CGFloat dotH;
@property (nonatomic, assign)GCOnlineLabelViewStyle style;

@property (nonatomic, assign)CGFloat dotLeft;
@property (nonatomic, assign)CGFloat titleLeft;
@property (nonatomic, assign)CGFloat rightOffsetX;


@end

@implementation QX9_GCOnlineLabelView_MY7

- (instancetype)initWithFontSize:(CGFloat)font
                           style:(GCOnlineLabelViewStyle)style
{
    self = [super init];
    if(self){
        _font = font;
        _style = style;
        _realH = (_font == 0) ? (12 + 6) : _font + 6;
        _dotH = 3;
        _dotLeft = 5;
        _rightOffsetX = 5;
        _titleLeft = 5;
        
        self.layer.cornerRadius = (_style == GCOnlineLabelViewStyle_Block) ? 2 : 0;
        [self configUI];
    }
    return self;
}


#pragma mark - 参数
- (void)configUI
{
   // [self.]
    UIView *superView = self;
    [superView addSubview:self.titleLb];
    [superView addSubview:self.dotImg];
    

    //CGFloat dotY = (self.realH-self.dotH)/2.0f;
   // self.dotImg.frame = CGRectMake(self.dotLeft, dotY, self.dotH, self.dotH);

   // CGFloat titleLeft = 5 ;
   // CGFloat titleY = (self.realH - self.font)/2.0f;
    //self.titleLb.frame = CGRectMake(self.dotImg.right +self.titleLeft, titleY, 0, self.font);
    
//    CGFloat rightOffsetY = 5;

    [self.dotImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(superView.mas_centerY);
        make.left.equalTo(@(self.dotLeft));
        make.height.width.equalTo(@(self.dotH));
    }];
    [self.titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(superView.mas_centerY);
        make.left.equalTo(self.dotImg.mas_right).offset(self.titleLeft);
        make.height.equalTo(@(self.realH));
        make.right.equalTo(superView.mas_right).offset(-self.rightOffsetX);
    }];
    
}


#pragma mark - getter

- (UILabel *)titleLb
{
    if(!_titleLb){
        _titleLb = UILabel.new;
        _titleLb.font = [UIFont systemFontOfSize:self.font];
        [_titleLb sizeToFit];
        
    }
    return _titleLb;
}

- (UIView *)dotImg
{
    if(!_dotImg){
        _dotImg = UIView.new;
        _dotImg.layer.cornerRadius = self.dotH/2.0f;
    }
    return _dotImg;
}

#pragma mark - public
- (void)reloadWithText:(NSString *)text
            online:(BOOL)online
{
    self.titleLb.text = text;
    [self.titleLb sizeToFit];
    
    if(self.style == GCOnlineLabelViewStyle_None){
        self.backgroundColor = UIColor.clearColor;
        UIColor *color = online ? [UIColor colorWithHexString:@"00c6ab"] : [UIColor colorWithHexString:@"8e8988"];
        self.dotImg.backgroundColor = color;
        self.titleLb.textColor = color;
    }else{
        UIColor *bgColor = online ? [UIColor colorWithHexString:@"d3fff7"] : [UIColor colorWithHexString:@"eaedf3"];
        UIColor *color = online ? [UIColor colorWithHexString:@"00c6ab"] : [UIColor colorWithHexString:@"8e8988"];
        self.backgroundColor = bgColor;
        self.dotImg.backgroundColor = color;
        self.titleLb.textColor = color;
    }
//    CGRect titleFrame = self.titleLb.frame;
//    titleFrame.size.width = self.titleLb.width;
//    self.titleLb.frame = titleFrame;
    
}


- (void)reloadWithOnlineItem:(GCUserOnlineItem *)onlineItem
{
    int64_t onlineTime = onlineItem.timestamp;
    int64_t serverTime = onlineItem.serverTimestamp;
    
    int interval = (int)(serverTime - onlineTime);
    
    BOOL online = NO;
    
    
    NSString *text = nil;
    if(interval <= 60 && interval >0){
        online = YES;
        text = @"在线";
    }else if (interval <= 3600){
        //online = NO;
        int min = (int)(interval/60);
        if(min <= 0){
            online = YES;
            text = @"在线";
        }else{
            online = NO;
            text = [NSString stringWithFormat:@"%d分钟前在线", min];
        }
       
    }else{
        online = NO;
        text = @"离线";
    }
    
    if(onlineItem.onlineInvisibility == 2){
        online = NO;
        text = @"离线";
    }
    
    [self reloadWithText:text online:online];
    
}

- (void)reloadWithOnlineTime:(int64_t)onlineTime
                  serverTime:(int64_t)serverTime
{
    int interval = (int)(serverTime - onlineTime);
    
    BOOL online = NO;
    NSString *text = nil;
    if(interval <= 60 && interval >0){
        online = YES;
        text = @"在线";
    }else if (interval <= 3600){
        //online = NO;
        int min = (int)(interval/60);
        if(min <= 0){
            online = YES;
            text = @"在线";
        }else{
            online = NO;
            text = [NSString stringWithFormat:@"%d分钟前在线", min];
        }
       
    }else{
        online = NO;
        text = @"离线";
    }
    
    [self reloadWithText:text online:online];
    
}

- (CGFloat)height
{
    return self.realH;
}

- (CGFloat)width
{
    return  CGRectGetMaxX(self.titleLb.frame) + self.rightOffsetX;
   // return self.titleLb.frame.;
}

@end

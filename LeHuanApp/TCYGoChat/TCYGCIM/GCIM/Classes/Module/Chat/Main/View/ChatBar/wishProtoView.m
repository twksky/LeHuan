//
//  wishProtoView.m
//  GCIM
//
//  Created by AI on 2025/12/15.
//

#import "wishProtoView.h"
#if __has_include(<GCPublic/GCPublic.h>)
#import <GCPublic/GCPublic.h>
#else
#import "GCPublic.h"
#endif
#import <Masonry/Masonry.h>
//#import <GCGift/GCGiftModuleService.h>

@interface wishProtoView ()

@property (nonatomic, copy)   NSString *contentText;
@property (nonatomic, copy)   WishProtoConfirmHandler confirmHandler;

@property (nonatomic, strong) UIView *overlayView;
@property (nonatomic, strong) UIImageView *bgImageView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UITextView *contentTextView;
@property (nonatomic, strong) UIButton *confirmButton;
//@property (nonatomic, strong) UIButton *closeButton;

@end

@implementation wishProtoView

- (instancetype)initWithText:(NSString *)text
              confirmHandler:(WishProtoConfirmHandler)confirmHandler {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _contentText = text ?: @"";
        _confirmHandler = [confirmHandler copy];
        [self setupSubviews];
    }
    return self;
}

- (void)setupSubviews {
    self.backgroundColor = [UIColor clearColor];
    
    // 遮罩
    self.overlayView = [[UIView alloc] init];
    self.overlayView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.5];
    [self addSubview:self.overlayView];
    [self.overlayView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    // 内容背景（紫色区域，300x334）
    self.bgImageView = [[UIImageView alloc] init];
    self.bgImageView.userInteractionEnabled = YES;
    UIImage *bgImage = [GCGiftModuleService imageNamed:@"wishProto_bg"];
    self.bgImageView.image = bgImage;
    [self addSubview:self.bgImageView];
    
    [self.bgImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self);
        make.size.mas_equalTo(CGSizeMake(300, 334));
    }];
    
    // 关闭按钮（左上角）
//    self.closeButton = [UIButton buttonWithType:UIButtonTypeCustom];
//    [self.closeButton setImage:[GCGiftModuleService imageNamed:@"gift_shiti_toast_close"] forState:UIControlStateNormal];
//    [self.closeButton addTarget:self action:@selector(dismiss) forControlEvents:UIControlEventTouchUpInside];
//    [self.bgImageView addSubview:self.closeButton];
//    [self.closeButton mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.bgImageView.mas_top).offset(8);
//        make.left.equalTo(self.bgImageView.mas_left).offset(8);
//        make.width.height.mas_equalTo(24);
//    }];
    
    // 标题
    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.text = @"心愿单系统免责声明";
    self.titleLabel.textColor = UIColor.whiteColor;
    self.titleLabel.font = GCFont_Medium(16);
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    [self.bgImageView addSubview:self.titleLabel];
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.bgImageView.mas_top).offset(24);
        make.left.equalTo(self.bgImageView.mas_left).offset(16);
        make.right.equalTo(self.bgImageView.mas_right).offset(-16);
        make.height.mas_equalTo(22);
    }];
    
    // 中间可滚动文本
    self.contentTextView = [[UITextView alloc] init];
    self.contentTextView.backgroundColor = [UIColor clearColor];
    self.contentTextView.textColor = UIColor.whiteColor;
    self.contentTextView.font = GCFont_Regular(14);
    self.contentTextView.text = self.contentText;
    self.contentTextView.editable = NO;
    self.contentTextView.scrollEnabled = YES;
    self.contentTextView.showsVerticalScrollIndicator = YES;
    self.contentTextView.textContainerInset = UIEdgeInsetsMake(0, 0, 0, 0);
    [self.bgImageView addSubview:self.contentTextView];
    [self.contentTextView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(12);
        make.left.equalTo(self.bgImageView.mas_left).offset(24);
        make.right.equalTo(self.bgImageView.mas_right).offset(-24);
        make.bottom.equalTo(self.bgImageView.mas_bottom).offset(-72);
    }];
    
    // 确认按钮
    self.confirmButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.confirmButton setTitle:@"我已知晓" forState:UIControlStateNormal];
    [self.confirmButton setTitleColor:[UIColor colorWithRed:0x7A/255.0
                                                     green:0x40/255.0
                                                      blue:0x1E/255.0
                                                     alpha:1.0]
                             forState:UIControlStateNormal];
    self.confirmButton.titleLabel.font = GCFont_Regular(14);
    self.confirmButton.backgroundColor = [UIColor colorWithRed:0xFE/255.0
                                                         green:0xF6/255.0
                                                          blue:0xBC/255.0
                                                         alpha:1.0];
    self.confirmButton.layer.cornerRadius = 20;
    self.confirmButton.layer.masksToBounds = YES;
    [self.confirmButton addTarget:self action:@selector(confirmAction) forControlEvents:UIControlEventTouchUpInside];
    [self.bgImageView addSubview:self.confirmButton];
    [self.confirmButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.bgImageView.mas_bottom).offset(-22);
        make.centerX.equalTo(self.bgImageView.mas_centerX);
        make.height.mas_equalTo(40);
        make.width.mas_equalTo(210);
    }];
}

#pragma mark - Public

- (void)showInView:(UIView *)superView {
    if (!superView) { return; }
    self.frame = superView.bounds;
    [superView addSubview:self];
    self.alpha = 0.0;
    self.bgImageView.transform = CGAffineTransformMakeScale(0.8, 0.8);
    
    [UIView animateWithDuration:0.25
                          delay:0
         usingSpringWithDamping:0.9
          initialSpringVelocity:10
                        options:UIViewAnimationOptionCurveEaseInOut
                     animations:^{
        self.alpha = 1.0;
        self.bgImageView.transform = CGAffineTransformIdentity;
    } completion:nil];
}

#pragma mark - Action

- (void)confirmAction {
    if (self.confirmHandler) {
        self.confirmHandler();
    }
    [self dismiss];
}

- (void)dismiss {
    [UIView animateWithDuration:0.2 animations:^{
        self.alpha = 0.0;
        self.bgImageView.transform = CGAffineTransformMakeScale(0.8, 0.8);
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

@end



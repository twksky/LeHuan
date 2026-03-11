//
//  GCHomeListItemGreetView.m
//  AFBrowser
//
//  Created by pst on 2022/2/15.
//

#import "QX9_GCHomeListItemGreetView_MY7.h"
#import "GCPublic.h"


@interface QX9_GCHomeListItemGreetView_MY7 ()
/* btn */
@property(nonatomic,strong)UIButton *greetBtn;
@property(nonatomic,strong)UIButton *videoBtn;


@end

@implementation QX9_GCHomeListItemGreetView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

#pragma mark -- data
-(void)setModel:(GCHomeListItemModel *)model{
    if (model.user.liked) {
       // [self.greetBtn setTitle:@"私信" forState:UIControlStateNormal];
        //[self.greetBtn setBackgroundColor:Color(@"2C7AEF")];
        
        if([MWCache.user isKai]){
            [self.greetBtn setImage:[UIImage imageNamed:@"home_chat2_icon"] forState:UIControlStateNormal];
        }else{
            [self.greetBtn setImage:[UIImage imageNamed:@"home_chat_icon"] forState:UIControlStateNormal];
        }
    }
    else{
        //[self.greetBtn setTitle:@"搭讪" forState:UIControlStateNormal];
       // [self.greetBtn setBackgroundColor:GCColor_Main];
        [self.greetBtn setImage:[UIImage imageNamed:@"home_greet_icon"] forState:UIControlStateNormal];
    }
}

+ (CGFloat)btnWidth
{
    return 74;
}

+ (CGFloat)viewWidth
{
    CGFloat btnWidth = [QX9_GCHomeListItemGreetView_MY7 btnWidth];
   // CGFloat width = btnWidth*2 +5;
    return btnWidth;
}


+ (CGFloat)viewHeight
{
    CGFloat btnHeight = [QX9_GCHomeListItemGreetView_MY7 btnHeight];
    CGFloat height = 2*btnHeight + 10;
    
    return height;
}

+ (CGFloat)btnHeight
{
    return 25;
}

#pragma mark -- UI

-(void)configSubviews{
    [self greetBtn];
    
    CGFloat btnWidth = [QX9_GCHomeListItemGreetView_MY7 btnWidth];
    
    CGFloat btnH = [QX9_GCHomeListItemGreetView_MY7 btnHeight];
   // BOOL isMale = MWCache.user.isMale;
    BOOL isMale = NO; // 无论男女隐藏打视频
    if(isMale){
        CGFloat space = 5;
        
        [self videoBtn];
        
        [_greetBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            //make.left.equalTo(_videoBtn.mas_right).offset(space);
            make.top.offset(0);
            make.centerX.offset(0);
           // make.centerY.equalTo(self.mas_centerY);
            make.width.equalTo(@(btnWidth));
            make.height.equalTo(@(btnH));
        }];
        _greetBtn.layer.cornerRadius = btnH/2.0;
        _greetBtn.layer.masksToBounds = YES;
        
        [_videoBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(_greetBtn.mas_bottom).offset(10);
            make.centerX.offset(0);
            make.width.equalTo(@(btnWidth));
            make.height.equalTo(@(btnH));
        }];
        
       
        
    }else{
        
        [_greetBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.mas_centerX);
            make.centerY.equalTo(self.mas_centerY);
            make.width.equalTo(@(btnWidth));
            make.height.equalTo(@(btnH));
        }];
        _greetBtn.layer.cornerRadius = btnH/2.0;
        _greetBtn.layer.masksToBounds = YES;
    }
}

-(UIButton *)videoBtn
{
    if(!_videoBtn){
        _videoBtn = UIButton.new;
        [_videoBtn setImage:[UIImage imageNamed:@"home_video_icon"] forState:UIControlStateNormal];
        [_videoBtn addTarget:self action:@selector(btnActions:) forControlEvents:UIControlEventTouchUpInside];
        _videoBtn.tag = 100;
        [self addSubview:_videoBtn];

    }
    return _videoBtn;
}

-(UIButton *)greetBtn{
    if (!_greetBtn) {
        _greetBtn = [UIButton new];
        [_greetBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        //[_greetBtn setBackgroundColor:GCColor_Main];
       // _greetBtn.titleLabel.font = Fnt(12);
        [_greetBtn addTarget:self action:@selector(btnActions:) forControlEvents:UIControlEventTouchUpInside];
        _greetBtn.tag = 101;
        [self addSubview:_greetBtn];
    }
    return _greetBtn;
}


#pragma mark - actions

- (void)btnActions:(UIButton *)btn
{
    NSInteger index = btn.tag - 100;
    
    !self.actionsHandler ?: self.actionsHandler(index);
}

@end

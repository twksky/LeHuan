//
//  LHHomeViewController.m
//  LeHuanApp
//
//  Created by twksky on 2024/12/16.
//

#import "LHHomeViewController.h"
#import "LeHuanApp-Swift.h"

@interface LHHomeViewController ()

@end

@implementation LHHomeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self fmakeClearTfunc:@"LeHuan".localized];
    [self initViews];
}

- (void)lh_seetingAct{
    
    [LHHttp POSTLOGWithClassString:NSStringFromClass([self class]) methodString:[NSString stringWithUTF8String:__FUNCTION__] success:^(NSInteger code, NSString * _Nonnull msg) {
        NSLog(@"++%@",msg);
    } failure:^(NSInteger code, NSString * _Nonnull msg) {
        NSLog(@"++%@",msg);
    }];
    
    LHMineBotherViewController *lh = [[LHMineBotherViewController alloc]init];
    [Global_lh_Current_VC.navigationController pushViewController:lh animated:YES];
}

- (void)sureAct:(UIButton *)button{
    switch (button.tag-100) {
        case 0:{
            
            if (@available(iOS 15.0, *)) {
                // 使用 SHSession
                LHSoudsViewController *lh = [[LHSoudsViewController alloc]init];
                [Global_lh_Current_VC.navigationController pushViewController:lh animated:YES];
            } else {
                // 提示用户功能不可用，或者使用其他方案
                [self.view showmsg:@"需要系统版本15及以上才能使用"];
            }
            [LHHttp POSTLOGWithClassString:NSStringFromClass([self class]) methodString:@"sureAct--0" success:^(NSInteger code, NSString * _Nonnull msg) {
                NSLog(@"++%@",msg);
            } failure:^(NSInteger code, NSString * _Nonnull msg) {
                NSLog(@"++%@",msg);
            }];
            
        }break;
        case 1:{
            LHDiQiuViewController *lh = [[LHDiQiuViewController alloc]init];
            [Global_lh_Current_VC.navigationController pushViewController:lh animated:YES];
            [LHHttp POSTLOGWithClassString:NSStringFromClass([self class]) methodString:@"sureAct--1" success:^(NSInteger code, NSString * _Nonnull msg) {
                NSLog(@"++%@",msg);
            } failure:^(NSInteger code, NSString * _Nonnull msg) {
                NSLog(@"++%@",msg);
            }];
        }break;
        case 2:{
            LHTieziViewController *lh = [[LHTieziViewController alloc]init];
            [Global_lh_Current_VC.navigationController pushViewController:lh animated:YES];
            [LHHttp POSTLOGWithClassString:NSStringFromClass([self class]) methodString:@"sureAct--2" success:^(NSInteger code, NSString * _Nonnull msg) {
                NSLog(@"++%@",msg);
            } failure:^(NSInteger code, NSString * _Nonnull msg) {
                NSLog(@"++%@",msg);
            }];
        }break;
        case 3:{
            LHTieziListViewController *lh = [[LHTieziListViewController alloc]init];
            [Global_lh_Current_VC.navigationController pushViewController:lh animated:YES];
            [LHHttp POSTLOGWithClassString:NSStringFromClass([self class]) methodString:@"sureAct--3" success:^(NSInteger code, NSString * _Nonnull msg) {
                NSLog(@"++%@",msg);
            } failure:^(NSInteger code, NSString * _Nonnull msg) {
                NSLog(@"++%@",msg);
            }];
        }break;
        case 4: {
              // 跳转到同城功能
              TCYGoChatViewController *tcyVC = [[TCYGoChatViewController alloc] init];
              [Global_lh_Current_VC.navigationController pushViewController:tcyVC animated:YES];
          }
          break;
            
        default:
            break;
    }
    
}

- (void)initViews{
    
    UIImageView *HomeBaseView = [[UIImageView alloc]initWithFrame:self.view.frame];
    [self.view addSubview:HomeBaseView];
    HomeBaseView.image = [UIImage imageNamed:@"homeBg"];
    HomeBaseView.contentMode = UIViewContentModeScaleAspectFill;
    HomeBaseView.layer.masksToBounds = YES;
    HomeBaseView.userInteractionEnabled = YES;
    
    UILabel *nameLabel = [[UILabel alloc]init];
    [HomeBaseView addSubview:nameLabel];
    [nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.basennn.mas_bottom).offset(-22);
        make.left.equalTo(@30);
    }];
    nameLabel.textAlignment = NSTextAlignmentLeft;
    nameLabel.font = [UIFont systemFontOfSize:20];
    nameLabel.textColor = UIColor.whiteColor;
    nameLabel.text = @"LeHuan".localized;
    
    UIButton *setBtn = [[UIButton alloc]init];
    [HomeBaseView addSubview:setBtn];
    [setBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(nameLabel.mas_centerY);
        make.right.equalTo(@-30);
        make.size.mas_equalTo(CGSizeMake(24, 24));
    }];
    [setBtn setImage:[UIImage imageNamed:@"icon_set"] forState:0];
    [setBtn addTarget:self action:@selector(lh_seetingAct) forControlEvents:UIControlEventTouchUpInside];
    
    
    float ww = (fScreenWidth-12*3)/2.0;
    float hh = ww/170*192;
    [self creatViewFrame:CGRectMake(12, SafeAreaTopHeight+20, ww, hh) title:@"识曲".localized content:@"通过音频进行识别曲库，仅支持琴键音节曲库".localized sureTitle:@"去识别".localized tag:0];
    [self creatViewFrame:CGRectMake(12*2+ww, SafeAreaTopHeight+20, ww, hh) title:@"音乐空间".localized content:@"沉浸式聆听各式各样的轻音乐".localized sureTitle:@"进入".localized tag:1];
    [self creatViewFrame:CGRectMake(12, SafeAreaTopHeight+20+hh+12, ww, hh) title:@"乐谱".localized content:@"查看乐谱文章或者教学".localized sureTitle:@"去查看".localized tag:2];
    [self creatViewFrame:CGRectMake(12*2+ww, SafeAreaTopHeight+20+12+hh, ww, hh) title:@"更多帖子".localized content:@"与其他爱好者交流技巧".localized sureTitle:@"去交流".localized tag:3];
    
}

- (void)creatViewFrame:(CGRect)frame title:(NSString *)title content:(NSString *)content sureTitle:(NSString *)suretitle tag:(int)tag{
    
    UIImageView *baseView = [[UIImageView alloc]initWithFrame:frame];
    [self.view addSubview:baseView];
    baseView.image = [UIImage imageNamed:@"itemBg"];
    baseView.contentMode = UIViewContentModeScaleAspectFill;
    baseView.layer.masksToBounds = YES;
    baseView.userInteractionEnabled = YES;
    
    UILabel *titleLabel = [[UILabel alloc]init];
    [baseView addSubview:titleLabel];
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(baseView.mas_top).offset(frame.size.height*6/192);
        make.centerX.equalTo(baseView.mas_centerX);
    }];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.font = [UIFont systemFontOfSize:16];
    titleLabel.textColor = KHEX(0xB35A00);
    titleLabel.text = title;
    
    
    UILabel *contentLabel = [[UILabel alloc]init];
    [baseView addSubview:contentLabel];
    [contentLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(baseView).insets(UIEdgeInsetsMake(frame.size.height*38/192, frame.size.width*32/170, frame.size.height*74/192, frame.size.width*32/170));
    }];
    contentLabel.textAlignment = NSTextAlignmentLeft;
    contentLabel.font = [UIFont systemFontOfSize:12];
    contentLabel.textColor = KHEX(0xCC7A29);
    contentLabel.text = content;
    contentLabel.numberOfLines = 0;
    
    
    UIButton *sureBtn = [[UIButton alloc]init];
    [baseView addSubview:sureBtn];
    [sureBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(baseView.mas_bottom).offset(-frame.size.height*16/192);
        make.centerX.equalTo(baseView.mas_centerX);
        make.size.mas_equalTo(CGSizeMake(128, 46));
    }];
    [sureBtn setBackgroundImage:[UIImage imageNamed:@"itemTitle"] forState:0];
    [sureBtn setTitle:suretitle forState:0];
    [sureBtn setTitleColor:KHEX(0xDC6368) forState:0];
    sureBtn.titleLabel.font = [UIFont systemFontOfSize:13];
    sureBtn.tag = tag+100;
    [sureBtn addTarget:self action:@selector(sureAct:) forControlEvents:UIControlEventTouchUpInside];
    
}




@end

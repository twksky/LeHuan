//
//  MWReplaceResourceViewController.m
//  MWLottieExtension_Example
//
//  Created by alfie on 2022/4/8.
//  Copyright © 2022 Alfie. All rights reserved.
//

#import "MWReplaceResourceViewController.h"
//#import <MWLottieExtension/LOTAnimationView+MWExtension.h>
#import "MWReplaceLottieTableViewCell.h"
#import "MWLottieModel.h"

@interface MWReplaceResourceViewController () <UITableViewDelegate, UITableViewDataSource>

/** table */
@property (nonatomic, strong) UITableView          *tableView;

/** 数据源 */
@property (nonatomic, strong) NSMutableArray <MWLottieModel *> *data;

@end

@implementation MWReplaceResourceViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
    self.data = NSMutableArray.array;
    // 数据
    static CGFloat cell_H = 50;
    static CGFloat bubble_W = 56;
    for (int i = 0; i < 100; i++) {
        MWLottieModel *model = MWLottieModel.new;
        model.animationFile = @"replace";
        model.cell_H = cell_H;
        model.bubble_W = bubble_W;
        MWLottieLayout *layout = MWLottieLayout.new;
        model.lottieLayout = layout;
        if (i % 3 == 1) {
            // 替换头像
            [layout setLayoutItem:[MWLottieLayoutItem itemWithImage:[UIImage imageNamed:@"replace1"]] forLayer:@"整体.头像"];
        } else if (i % 3 == 2) {
            // 替换文本
            MWLottieLayoutItem *item = [MWLottieLayoutItem itemWithText:@"土土土土土土土土土土"];
            item.textColor = UIColor.blueColor;
    //        item.font = [UIFont systemFontOfSize:8];
    //        item.size = CGSizeMake(200, 20);
            item.maxLength = 6;
    //        item.lineBreakMode = NSLineBreakByWordWrapping;
            [layout setLayoutItem:item forLayer:@"整体.木木木木木"];
            [layout setLayoutItem:[MWLottieLayoutItem itemWithText:@"东梨东梨东"] forLayer:@"整体.西梨西梨西"];
    //        MWLottieLayoutItem *countItem = [MWLottieLayoutItem itemWithText:[NSString stringWithFormat:@"%lu", indexPath.row]];
    //        countItem.size = CGSizeMake(60, 20);
    //        [_animationView.layout setLayoutItem:countItem forLayer:@"整体.乘几.2"];
    //        [_animationView.layout setLayoutItem:[MWLottieLayoutItem itemWithText:@"替换"] forLayer:@"整体.赠送"];
        }
        [self.data addObject:model];
    }
    
    // tableView
    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds style:(UITableViewStylePlain)];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    [self.view addSubview:self.tableView];
    
}


#pragma mark - UITableViewDelegate
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.data.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    MWReplaceLottieTableViewCell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"MWReplaceLottieTableViewCell"];
    if (!cell) {
        cell = [[MWReplaceLottieTableViewCell alloc] initWithStyle:(UITableViewCellStyleDefault) reuseIdentifier:@"MWReplaceLottieTableViewCell"];
    }
    [cell attachData:self.data[indexPath.row] atIndexPath:indexPath];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return self.data[indexPath.row].cell_H;
}



@end

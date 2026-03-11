//
//  MWViewController.m
//  MWLottieExtension
//
//  Created by Alfie on 04/07/2022.
//  Copyright (c) 2022 Alfie. All rights reserved.
//

#import "MWViewController.h"
#import "MWTransformViewController.h"
#import "MWReplaceResourceViewController.h"

@interface MWViewController () <UITableViewDelegate, UITableViewDataSource>

/** table */
@property (nonatomic, strong) UITableView          *tableView;

@end

@implementation MWViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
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
    return 2;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [self.tableView dequeueReusableCellWithIdentifier:@"UITableViewCell"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:(UITableViewCellStyleDefault) reuseIdentifier:@"UITableViewCell"];
    }
    switch (indexPath.row) {
        case 0:
            cell.textLabel.text = @"Lottie拉伸";
            break;
            
        case 1:
            cell.textLabel.text = @"Lottie素材替换";
            break;
            
        default:
            break;
    }
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 50;
}


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    switch (indexPath.row) {
        case 0:
            [self.navigationController pushViewController:MWTransformViewController.new animated:YES];
            break;
            
        case 1:
            [self.navigationController pushViewController:MWReplaceResourceViewController.new animated:YES];
            break;
            
        default:
            break;
    }
}


@end

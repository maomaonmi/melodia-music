<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>音准挑战 - Vibe Music</title>

    <script>
        window.contextPath = '${pageContext.request.contextPath}';
    </script>

    <%@ include file="common.jsp" %>

    <style type="text/css">
        /* K歌页面容器 */
        .karaoke-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }

        /* 页面标题 */
        .karaoke-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            padding: 0 10px;
        }

        .karaoke-header-left {
            text-align: left;
        }

        .karaoke-header-right {
            display: flex;
            align-items: center;
        }

        .karaoke-title {
            font-size: 32px;
            font-weight: 700;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            margin-bottom: 10px;
        }

        .karaoke-subtitle {
            color: #666;
            font-size: 16px;
        }

        /* 演唱历史导航按钮 */
        .history-nav-btn {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 10px 20px;
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            color: #fff;
            border: none;
            border-radius: 25px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 15px rgba(245, 87, 108, 0.3);
        }

        .history-nav-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(245, 87, 108, 0.4);
        }

        .history-nav-btn span:first-child {
            font-size: 18px;
        }

        /* 选歌区域 */
        .song-selector {
            background: #fff;
            border-radius: 16px;
            padding: 24px;
            margin-bottom: 24px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
        }

        .song-selector-title {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 16px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .song-search-box {
            display: flex;
            gap: 12px;
            margin-bottom: 20px;
        }

        .song-search-input {
            flex: 1;
            padding: 12px 16px;
            border: 2px solid #e0e0e0;
            border-radius: 12px;
            font-size: 16px;
            transition: border-color 0.3s;
        }

        .song-search-input:focus {
            outline: none;
            border-color: #667eea;
        }

        .song-search-btn {
            padding: 12px 24px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: #fff;
            border: none;
            border-radius: 12px;
            font-size: 16px;
            cursor: pointer;
            transition: transform 0.2s;
        }

        .song-search-btn:hover {
            transform: translateY(-2px);
        }

        /* 歌曲列表 */
        .song-list {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 16px;
            max-height: 300px;
            overflow-y: auto;
        }

        .song-item {
            background: #f8f9fa;
            border-radius: 12px;
            padding: 16px;
            cursor: pointer;
            transition: all 0.3s;
            border: 2px solid transparent;
        }

        .song-item:hover {
            background: #e9ecef;
            transform: translateY(-2px);
        }

        .song-item.selected {
            border-color: #667eea;
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.1) 0%, rgba(118, 75, 162, 0.1) 100%);
        }

        .song-item-cover {
            width: 100%;
            aspect-ratio: 1;
            border-radius: 8px;
            object-fit: cover;
            margin-bottom: 12px;
        }

        .song-item-name {
            font-size: 14px;
            font-weight: 600;
            color: #333;
            margin-bottom: 4px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .song-item-artist {
            font-size: 12px;
            color: #666;
        }

        /* 主舞台区域 */
        .stage-area {
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
            border-radius: 20px;
            padding: 24px;
            margin-bottom: 24px;
            position: relative;
            overflow: hidden;
        }

        /* 歌曲信息显示 */
        .stage-song-info {
            display: flex;
            align-items: center;
            gap: 20px;
            margin-bottom: 20px;
        }

        .stage-song-cover {
            width: 80px;
            height: 80px;
            border-radius: 12px;
            object-fit: cover;
        }

        .stage-song-details {
            flex: 1;
        }

        .stage-song-name {
            font-size: 24px;
            font-weight: 700;
            color: #fff;
            margin-bottom: 4px;
        }

        .stage-song-artist {
            font-size: 16px;
            color: rgba(255, 255, 255, 0.7);
        }

        /* 音准可视化画布 */
        .visualizer-wrapper {
            position: relative;
            width: 100%;
            height: 350px;
            background: rgba(0, 0, 0, 0.3);
            border-radius: 16px;
            overflow: hidden;
            margin-bottom: 20px;
        }

        .visualizer-canvas {
            width: 100%;
            height: 100%;
        }

        /* 实时信息显示 */
        .realtime-info {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 16px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 12px;
        }

        .current-note-display {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .current-note-label {
            color: rgba(255, 255, 255, 0.6);
            font-size: 14px;
        }

        .current-note-value {
            font-size: 32px;
            font-weight: 700;
            color: #4facfe;
            min-width: 60px;
        }

        .current-freq-display {
            color: rgba(255, 255, 255, 0.8);
            font-size: 14px;
        }

        .current-rating {
            padding: 8px 20px;
            border-radius: 20px;
            font-size: 18px;
            font-weight: 700;
            text-transform: uppercase;
        }

        .rating-perfect { background: linear-gradient(135deg, #FFD700 0%, #FFA500 100%); color: #000; }
        .rating-great { background: linear-gradient(135deg, #00FF00 0%, #32CD32 100%); color: #fff; }
        .rating-good { background: linear-gradient(135deg, #00BFFF 0%, #1E90FF 100%); color: #fff; }
        .rating-ok { background: linear-gradient(135deg, #FFA500 0%, #FF8C00 100%); color: #fff; }
        .rating-miss { background: linear-gradient(135deg, #FF4444 0%, #CC0000 100%); color: #fff; }

        /* 控制面板 */
        .control-panel {
            display: flex;
            justify-content: center;
            gap: 16px;
            margin-top: 20px;
        }

        .control-btn {
            padding: 16px 32px;
            border: none;
            border-radius: 30px;
            font-size: 18px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .start-btn {
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
            color: #fff;
        }

        .start-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(79, 172, 254, 0.4);
        }

        .start-btn.recording {
            background: linear-gradient(135deg, #FF4444 0%, #CC0000 100%);
            animation: pulse 1.5s infinite;
        }

        @keyframes pulse {
            0%, 100% { box-shadow: 0 0 0 0 rgba(255, 68, 68, 0.4); }
            50% { box-shadow: 0 0 0 15px rgba(255, 68, 68, 0); }
        }

        .stop-btn {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            color: #fff;
        }

        .stop-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(245, 87, 108, 0.4);
        }

        /* 结果面板 */
        .result-panel {
            display: none;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 20px;
            padding: 40px;
            text-align: center;
            color: #fff;
        }

        .result-panel.show {
            display: block;
            animation: slideUp 0.5s ease;
        }

        @keyframes slideUp {
            from {
                opacity: 0;
                transform: translateY(30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .result-score {
            font-size: 72px;
            font-weight: 700;
            margin-bottom: 10px;
        }

        .result-grade {
            font-size: 36px;
            margin-bottom: 20px;
        }

        .result-stats {
            display: flex;
            justify-content: center;
            gap: 40px;
            margin-bottom: 30px;
        }

        .result-stat-item {
            text-align: center;
        }

        .result-stat-value {
            font-size: 28px;
            font-weight: 700;
        }

        .result-stat-label {
            font-size: 14px;
            opacity: 0.8;
        }

        .result-actions {
            display: flex;
            justify-content: center;
            gap: 16px;
        }

        .result-btn {
            padding: 12px 24px;
            border: 2px solid #fff;
            background: transparent;
            color: #fff;
            border-radius: 25px;
            font-size: 16px;
            cursor: pointer;
            transition: all 0.3s;
        }

        .result-btn:hover {
            background: #fff;
            color: #667eea;
        }

        /* 音量指示器 */
        .volume-indicator {
            position: absolute;
            right: 20px;
            top: 50%;
            transform: translateY(-50%);
            width: 10px;
            height: 100px;
            background: rgba(255, 255, 255, 0.2);
            border-radius: 5px;
            overflow: hidden;
        }

        .volume-level {
            position: absolute;
            bottom: 0;
            width: 100%;
            background: linear-gradient(to top, #4facfe, #00f2fe);
            border-radius: 5px;
            transition: height 0.1s;
        }

        /* 提示信息 */
        .tips-section {
            background: #fff;
            border-radius: 16px;
            padding: 24px;
            margin-top: 24px;
        }

        .tips-title {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 16px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .tips-list {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 16px;
        }

        .tip-item {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            padding: 12px;
            background: #f8f9fa;
            border-radius: 12px;
        }

        .tip-icon {
            font-size: 24px;
        }

        .tip-text {
            font-size: 14px;
            color: #666;
            line-height: 1.5;
        }

        /* 结算弹窗样式 */
        .score-modal {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.8);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 9999;
            backdrop-filter: blur(10px);
        }

        .score-modal.show {
            display: flex;
            animation: fadeIn 0.3s ease;
        }

        @keyframes fadeIn {
            from { opacity: 0; }
            to { opacity: 1; }
        }

        /* 关闭按钮样式 */
        .score-modal-close {
            position: absolute;
            top: 20px;
            right: 20px;
            width: 36px;
            height: 36px;
            border: none;
            background: rgba(255, 255, 255, 0.1);
            color: rgba(255, 255, 255, 0.6);
            font-size: 24px;
            line-height: 1;
            border-radius: 50%;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            z-index: 10;
        }

        .score-modal-close:hover {
            background: rgba(255, 255, 255, 0.2);
            color: #fff;
            transform: rotate(90deg);
        }

        .score-report {
            position: relative;
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
            border-radius: 24px;
            padding: 40px;
            max-width: 600px;
            width: 90%;
            max-height: 90vh;
            overflow-y: auto;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.5);
            animation: slideUp 0.5s ease;
        }

        @keyframes slideUp {
            from {
                transform: translateY(50px);
                opacity: 0;
            }
            to {
                transform: translateY(0);
                opacity: 1;
            }
        }

        .score-circle {
            width: 180px;
            height: 180px;
            border-radius: 50%;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            margin: 0 auto 30px;
            box-shadow: 0 10px 40px rgba(102, 126, 234, 0.4);
            position: relative;
        }

        .score-circle::before {
            content: '';
            position: absolute;
            top: -5px;
            left: -5px;
            right: -5px;
            bottom: -5px;
            border-radius: 50%;
            background: linear-gradient(135deg, #FFD700 0%, #FFA500 100%);
            z-index: -1;
            animation: pulse 2s infinite;
        }

        @keyframes pulse {
            0%, 100% { transform: scale(1); opacity: 0.8; }
            50% { transform: scale(1.05); opacity: 0.5; }
        }

        .score-value {
            font-size: 64px;
            font-weight: 800;
            color: #fff;
            line-height: 1;
        }

        .score-label {
            font-size: 18px;
            color: rgba(255, 255, 255, 0.8);
            margin-top: 5px;
        }

        .beat-text {
            text-align: center;
            font-size: 20px;
            color: #FFD700;
            margin-bottom: 30px;
            animation: glow 2s ease-in-out infinite;
        }

        @keyframes glow {
            0%, 100% { text-shadow: 0 0 10px rgba(255, 215, 0, 0.5); }
            50% { text-shadow: 0 0 20px rgba(255, 215, 0, 0.8), 0 0 30px rgba(255, 215, 0, 0.6); }
        }

        /* AI 音准分析区域 */
        .ai-analysis-section {
            background: rgba(0, 0, 0, 0.4);
            border-radius: 16px;
            padding: 20px;
            margin-bottom: 24px;
            border: 1px solid rgba(82, 196, 26, 0.2);
        }

        .ai-analysis-title {
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 16px;
            font-weight: 600;
            color: #fff;
            margin-bottom: 15px;
        }

        .ai-analysis-title .ai-icon {
            font-size: 20px;
        }

        .ai-analysis-title .ai-badge {
            background: linear-gradient(135deg, #52c41a, #389e0d);
            color: #fff;
            font-size: 10px;
            padding: 2px 8px;
            border-radius: 10px;
            font-weight: 600;
        }

        .ai-canvas-container {
            width: 100%;
            height: 250px;
            background: #0a0a0a;
            border-radius: 8px;
            overflow: hidden;
            margin-bottom: 12px;
        }

        .ai-canvas-container canvas {
            width: 100%;
            height: 100%;
        }

        .ai-legend {
            display: flex;
            justify-content: center;
            gap: 30px;
            font-size: 13px;
            color: rgba(255, 255, 255, 0.7);
        }

        .legend-item {
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .legend-line {
            width: 24px;
            height: 3px;
            border-radius: 2px;
        }

        /* 演唱历史弹窗 */
        .history-modal {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.85);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 10000;
            backdrop-filter: blur(10px);
        }

        .history-modal.show {
            display: flex;
            animation: fadeIn 0.3s ease;
        }

        .history-panel {
            position: relative;
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
            border-radius: 24px;
            padding: 30px;
            max-width: 700px;
            width: 90%;
            max-height: 85vh;
            overflow-y: auto;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.5);
        }

        .history-panel.detail-panel {
            max-width: 850px;
        }

        .history-modal-close {
            position: absolute;
            top: 15px;
            right: 15px;
            width: 36px;
            height: 36px;
            border: none;
            background: rgba(255, 255, 255, 0.1);
            color: rgba(255, 255, 255, 0.6);
            font-size: 24px;
            line-height: 1;
            border-radius: 50%;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            z-index: 10;
        }

        .history-modal-close:hover {
            background: rgba(255, 255, 255, 0.2);
            color: #fff;
            transform: rotate(90deg);
        }

        .history-header {
            text-align: center;
            margin-bottom: 25px;
        }

        .history-header h2 {
            font-size: 24px;
            color: #fff;
            margin-bottom: 8px;
        }

        .history-header p {
            font-size: 14px;
            color: rgba(255, 255, 255, 0.5);
        }

        .history-list-container {
            max-height: 500px;
            overflow-y: auto;
        }

        .history-empty {
            text-align: center;
            padding: 60px 20px;
            color: rgba(255, 255, 255, 0.4);
            font-size: 16px;
        }

        .history-item {
            background: rgba(255, 255, 255, 0.05);
            border-radius: 12px;
            padding: 15px 20px;
            margin-bottom: 12px;
            display: flex;
            align-items: center;
            gap: 15px;
            cursor: pointer;
            transition: all 0.3s ease;
            border: 1px solid transparent;
        }

        .history-item:hover {
            background: rgba(255, 255, 255, 0.1);
            border-color: rgba(102, 126, 234, 0.5);
            transform: translateX(5px);
        }

        .history-item-score {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            flex-shrink: 0;
        }

        .history-item-score span {
            font-size: 20px;
            font-weight: 700;
            color: #fff;
        }

        .history-item-score small {
            font-size: 10px;
            color: rgba(255, 255, 255, 0.7);
        }

        .history-item-info {
            flex: 1;
            min-width: 0;
        }

        .history-item-song {
            font-size: 16px;
            font-weight: 600;
            color: #fff;
            margin-bottom: 4px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .history-item-artist {
            font-size: 13px;
            color: rgba(255, 255, 255, 0.5);
            margin-bottom: 6px;
        }

        .history-item-meta {
            display: flex;
            gap: 15px;
            font-size: 12px;
            color: rgba(255, 255, 255, 0.4);
        }

        .history-item-date {
            font-size: 12px;
            color: rgba(255, 255, 255, 0.3);
            white-space: nowrap;
        }

        /* 历史详情 */
        .history-detail-header {
            text-align: center;
            margin-bottom: 20px;
        }

        .history-detail-header h3 {
            font-size: 20px;
            color: #fff;
            margin-bottom: 5px;
        }

        .history-detail-header p {
            font-size: 13px;
            color: rgba(255, 255, 255, 0.5);
        }

        .history-detail-score {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 30px;
            margin-bottom: 25px;
            padding: 20px;
            background: rgba(255, 255, 255, 0.03);
            border-radius: 16px;
        }

        .detail-score-circle {
            width: 100px;
            height: 100px;
            border-radius: 50%;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            box-shadow: 0 10px 30px rgba(102, 126, 234, 0.3);
        }

        .detail-score-circle span {
            font-size: 36px;
            font-weight: 800;
            color: #fff;
        }

        .detail-score-circle small {
            font-size: 14px;
            color: rgba(255, 255, 255, 0.8);
        }

        .detail-stats {
            text-align: left;
        }

        .detail-stats div {
            font-size: 14px;
            color: rgba(255, 255, 255, 0.7);
            margin-bottom: 8px;
        }

        .detail-stats span {
            color: #FFD700;
            font-weight: 600;
        }

        .rank-section {
            background: rgba(255, 255, 255, 0.05);
            border-radius: 16px;
            padding: 24px;
            margin-bottom: 24px;
        }

        .rank-title {
            font-size: 18px;
            font-weight: 600;
            color: #fff;
            margin-bottom: 16px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .rank-list {
            list-style: none;
        }

        .rank-item {
            display: flex;
            align-items: center;
            padding: 12px;
            background: rgba(255, 255, 255, 0.05);
            border-radius: 10px;
            margin-bottom: 8px;
            transition: all 0.3s;
        }

        .rank-item:hover {
            background: rgba(255, 255, 255, 0.1);
            transform: translateX(5px);
        }

        .rank-item.current-user {
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.3) 0%, rgba(118, 75, 162, 0.3) 100%);
            border: 1px solid rgba(102, 126, 234, 0.5);
        }

        .rank-number {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            display: flex;
            justify-content: center;
            align-items: center;
            font-weight: 700;
            font-size: 14px;
            margin-right: 12px;
        }

        .rank-1 { background: linear-gradient(135deg, #FFD700 0%, #FFA500 100%); color: #000; }
        .rank-2 { background: linear-gradient(135deg, #C0C0C0 0%, #A0A0A0 100%); color: #000; }
        .rank-3 { background: linear-gradient(135deg, #CD7F32 0%, #B87333 100%); color: #fff; }
        .rank-other { background: rgba(255, 255, 255, 0.1); color: #fff; }

        .rank-user {
            flex: 1;
            color: #fff;
            font-size: 14px;
        }

        .rank-score {
            font-size: 18px;
            font-weight: 700;
            color: #4facfe;
        }

        .modal-actions {
            display: flex;
            gap: 16px;
            justify-content: center;
        }

        .modal-btn {
            padding: 14px 32px;
            border: none;
            border-radius: 30px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
        }

        .modal-btn-primary {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: #fff;
        }

        .modal-btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(102, 126, 234, 0.4);
        }

        .modal-btn-secondary {
            background: transparent;
            color: #fff;
            border: 2px solid rgba(255, 255, 255, 0.3);
        }

        .modal-btn-secondary:hover {
            background: rgba(255, 255, 255, 0.1);
            border-color: rgba(255, 255, 255, 0.5);
        }

        .modal-btn-ai {
            background: linear-gradient(135deg, #FFD700 0%, #FFA500 100%);
            color: #1a1a2e;
            font-weight: 600;
            animation: pulse-glow 2s infinite;
        }

        .modal-btn-ai:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(255, 215, 0, 0.5);
        }

        .modal-btn-ai:disabled {
            background: #666;
            color: #999;
            animation: none;
            cursor: not-allowed;
        }

        /* AI 加载动画样式 */
        .ai-loading-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(135deg, rgba(26, 26, 46, 0.95) 0%, rgba(22, 33, 62, 0.95) 100%);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 9998;
            backdrop-filter: blur(10px);
        }

        .ai-loading-overlay.show {
            display: flex;
            animation: fadeIn 0.3s ease;
        }

        .ai-loading-content {
            text-align: center;
            max-width: 500px;
            padding: 40px;
        }

        .ai-loading-icon {
            width: 120px;
            height: 120px;
            margin: 0 auto 30px;
            position: relative;
        }

        .ai-loading-icon::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            border: 4px solid transparent;
            border-top-color: #667eea;
            border-radius: 50%;
            animation: spin 1s linear infinite;
        }

        .ai-loading-icon::after {
            content: '';
            position: absolute;
            top: 10px;
            left: 10px;
            right: 10px;
            bottom: 10px;
            border: 4px solid transparent;
            border-top-color: #764ba2;
            border-radius: 50%;
            animation: spin 0.8s linear infinite reverse;
        }

        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }

        .ai-loading-title {
            font-size: 28px;
            font-weight: 700;
            color: #fff;
            margin-bottom: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }

        .ai-loading-title .ai-badge {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }

        .ai-loading-message {
            font-size: 16px;
            color: rgba(255, 255, 255, 0.7);
            margin-bottom: 30px;
            min-height: 24px;
        }

        .ai-progress-bar {
            width: 100%;
            height: 8px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 4px;
            overflow: hidden;
            margin-bottom: 10px;
        }

        .ai-progress-fill {
            height: 100%;
            background: linear-gradient(90deg, #667eea 0%, #764ba2 50%, #667eea 100%);
            background-size: 200% 100%;
            border-radius: 4px;
            transition: width 0.3s ease;
            animation: shimmer 2s linear infinite;
        }

        @keyframes shimmer {
            0% { background-position: 200% 0; }
            100% { background-position: -200% 0; }
        }

        .ai-progress-text {
            font-size: 14px;
            color: rgba(255, 255, 255, 0.5);
        }

        .ai-loading-steps {
            margin-top: 30px;
            text-align: left;
        }

        .ai-step {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 8px 0;
            color: rgba(255, 255, 255, 0.4);
            font-size: 14px;
            transition: all 0.3s;
        }

        .ai-step.active {
            color: #fff;
        }

        .ai-step.completed {
            color: #4facfe;
        }

        .ai-step-icon {
            width: 24px;
            height: 24px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 12px;
            background: rgba(255, 255, 255, 0.1);
        }

        .ai-step.active .ai-step-icon {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            animation: pulse 1.5s infinite;
        }

        .ai-step.completed .ai-step-icon {
            background: #4facfe;
        }

        /* AI 调音提示样式 */
        .ai-tuning-toast {
            position: fixed;
            top: 80px;
            left: 50%;
            transform: translateX(-50%) translateY(-20px);
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.95) 0%, rgba(118, 75, 162, 0.95) 100%);
            color: #fff;
            padding: 12px 24px;
            border-radius: 30px;
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 14px;
            font-weight: 500;
            box-shadow: 0 10px 40px rgba(102, 126, 234, 0.4);
            opacity: 0;
            transition: all 0.3s ease;
            z-index: 10000;
            backdrop-filter: blur(10px);
        }

        .ai-tuning-toast.show {
            opacity: 1;
            transform: translateX(-50%) translateY(0);
        }

        .ai-toast-icon {
            font-size: 18px;
            animation: sparkle 1s ease infinite;
        }

        @keyframes sparkle {
            0%, 100% { transform: scale(1) rotate(0deg); }
            50% { transform: scale(1.2) rotate(10deg); }
        }

        .ai-toast-text {
            white-space: nowrap;
        }

        /* AI 均衡器可视化 */
        .ai-eq-visualizer {
            display: flex;
            align-items: flex-end;
            justify-content: center;
            gap: 8px;
            height: 60px;
            padding: 10px 20px;
            background: rgba(0, 0, 0, 0.3);
            border-radius: 10px;
            margin: 10px 0;
            opacity: 0.5;
            transition: all 0.3s ease;
        }

        .ai-eq-visualizer.active {
            opacity: 1;
            background: rgba(102, 126, 234, 0.2);
        }

        .eq-bar {
            width: 20px;
            height: 50%;
            border-radius: 4px;
            transition: height 0.05s linear, background 0.3s ease;
            box-shadow: 0 0 10px rgba(255, 255, 255, 0.2);
            animation: eq-glow 1.5s ease-in-out infinite alternate;
            will-change: height;
        }

        @keyframes eq-glow {
            from {
                box-shadow: 0 0 5px rgba(255, 255, 255, 0.2);
            }
            to {
                box-shadow: 0 0 15px rgba(255, 255, 255, 0.5);
            }
        }

        .eq-bar-low {
            background: linear-gradient(to top, #667eea, #764ba2);
        }

        .eq-bar-mid {
            background: linear-gradient(to top, #f093fb, #f5576c);
        }

        .eq-bar-high {
            background: linear-gradient(to top, #4facfe, #00f2fe);
        }

        .eq-labels {
            display: flex;
            justify-content: space-around;
            font-size: 10px;
            color: rgba(255, 255, 255, 0.6);
            margin-top: 5px;
        }

        /* AI 调音状态指示器 */
        .ai-tuning-indicator {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 4px 12px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 20px;
            font-size: 12px;
            color: #fff;
            animation: pulse-glow 2s ease infinite;
        }

        @keyframes pulse-glow {
            0%, 100% { box-shadow: 0 0 5px rgba(102, 126, 234, 0.5); }
            50% { box-shadow: 0 0 20px rgba(102, 126, 234, 0.8); }
        }

        .ai-indicator-dot {
            width: 6px;
            height: 6px;
            background: #fff;
            border-radius: 50%;
            animation: blink 1s ease infinite;
        }

        @keyframes blink {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.3; }
        }

        @keyframes fadeInOut {
            0% { opacity: 0; transform: translateX(-50%) translateY(20px); }
            20% { opacity: 1; transform: translateX(-50%) translateY(0); }
            80% { opacity: 1; transform: translateX(-50%) translateY(0); }
            100% { opacity: 0; transform: translateX(-50%) translateY(-20px); }
        }

        /* AI 歌手化结果弹窗 */
        .voice-clone-result-modal {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.8);
            display: flex;
            justify-content: center;
            align-items: center;
            z-index: 10000;
            animation: fadeIn 0.3s ease;
        }

        .voice-clone-result-panel {
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
            border-radius: 20px;
            padding: 40px;
            max-width: 500px;
            width: 90%;
            position: relative;
            border: 1px solid rgba(255, 215, 0, 0.3);
            box-shadow: 0 20px 60px rgba(255, 215, 0, 0.2);
        }

        .voice-clone-close {
            position: absolute;
            top: 15px;
            right: 15px;
            background: none;
            border: none;
            color: #fff;
            font-size: 24px;
            cursor: pointer;
            opacity: 0.7;
            transition: opacity 0.3s;
        }

        .voice-clone-close:hover {
            opacity: 1;
        }

        .voice-clone-result-header {
            text-align: center;
            margin-bottom: 30px;
        }

        .voice-clone-icon {
            font-size: 60px;
            margin-bottom: 15px;
        }

        .voice-clone-result-header h3 {
            font-size: 24px;
            color: #FFD700;
            margin-bottom: 10px;
        }

        .voice-clone-result-header p {
            color: rgba(255, 255, 255, 0.7);
            font-size: 14px;
        }

        .voice-clone-player-container {
            background: rgba(0, 0, 0, 0.3);
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 25px;
        }

        .voice-clone-audio {
            width: 100%;
            height: 40px;
            border-radius: 20px;
        }

        .voice-clone-actions {
            display: flex;
            gap: 15px;
            justify-content: center;
        }

        .voice-clone-download,
        .voice-clone-share {
            padding: 12px 24px;
            border: none;
            border-radius: 25px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
        }

        .voice-clone-download {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: #fff;
        }

        .voice-clone-download:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(102, 126, 234, 0.4);
        }

        .voice-clone-share {
            background: transparent;
            color: #fff;
            border: 2px solid rgba(255, 255, 255, 0.3);
        }

        .voice-clone-share:hover {
            background: rgba(255, 255, 255, 0.1);
            border-color: rgba(255, 255, 255, 0.5);
        }

        /* AI 加载层阶段样式 */
        .ai-loading-stages {
            display: flex;
            justify-content: center;
            gap: 30px;
            margin-top: 20px;
        }

        .ai-stage {
            color: rgba(255, 255, 255, 0.4);
            font-size: 12px;
            position: relative;
            padding-left: 20px;
        }

        .ai-stage::before {
            content: '';
            position: absolute;
            left: 0;
            top: 50%;
            transform: translateY(-50%);
            width: 12px;
            height: 12px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.2);
        }

        .ai-stage.active {
            color: #667eea;
        }

        .ai-stage.active::before {
            background: #667eea;
            animation: pulse 1s infinite;
        }

        .ai-stage.completed {
            color: #52c41a;
        }

        .ai-stage.completed::before {
            background: #52c41a;
        }
    </style>

    <!-- 引入音高检测和可视化脚本 -->
    <script src="${pageContext.request.contextPath}/static/js/pitch-detector.js?v=2"></script>
    <script src="${pageContext.request.contextPath}/static/js/score-visualizer.js?v=2"></script>
    <script src="${pageContext.request.contextPath}/static/js/audio-processor.js?v=2"></script>
    <script src="${pageContext.request.contextPath}/static/js/ai-karaoke-painter.js?v=2"></script>
</head>
<body>
    <div class="container">
        <main class="main-content">
            <div class="karaoke-container">
                <!-- 页面标题 -->
                <div class="karaoke-header">
                    <div class="karaoke-header-left">
                        <h1 class="karaoke-title">🎤 音准挑战</h1>
                        <p class="karaoke-subtitle">实时检测你的音准，挑战最高分！</p>
                    </div>
                    <div class="karaoke-header-right">
                        <button class="history-nav-btn" onclick="showHistoryModal()">
                            <span>📜</span>
                            <span>演唱历史</span>
                        </button>
                    </div>
                </div>

                <!-- 选歌区域 -->
                <div class="song-selector" id="songSelector">
                    <div class="song-selector-title">
                        <span>🎵</span> 选择歌曲
                    </div>
                    <div class="song-search-box">
                        <input type="text" class="song-search-input" id="songSearchInput" placeholder="搜索歌曲名称或歌手...">
                        <button class="song-search-btn" id="searchBtn">搜索</button>
                    </div>
                    <div class="song-list" id="songList">
                        <!-- 歌曲列表将通过 JavaScript 动态生成 -->
                    </div>
                </div>

                <!-- 主舞台区域 -->
                <div class="stage-area" id="stageArea">
                    <!-- 歌曲信息 -->
                    <div class="stage-song-info">
                        <img class="stage-song-cover" id="stageSongCover" src="https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover&image_size=square" alt="歌曲封面">
                        <div class="stage-song-details">
                            <div class="stage-song-name" id="stageSongName">请选择歌曲</div>
                            <div class="stage-song-artist" id="stageSongArtist">-</div>
                            <!-- AI 调音指示器 -->
                            <div id="aiTuningIndicator" class="ai-tuning-indicator" style="display: none;">
                                <div class="ai-indicator-dot"></div>
                                <span class="tuning-name">AI 智能调音</span>
                            </div>
                        </div>
                    </div>

                    <!-- AI 均衡器可视化 -->
                    <div id="aiEqVisualizer" class="ai-eq-visualizer">
                        <div class="eq-bar eq-bar-low"></div>
                        <div class="eq-bar eq-bar-mid"></div>
                        <div class="eq-bar eq-bar-high"></div>
                    </div>
                    <div class="eq-labels">
                        <span>低音</span>
                        <span>中音</span>
                        <span>高音</span>
                    </div>

                    <!-- 音准可视化画布 -->
                    <div class="visualizer-wrapper">
                        <canvas id="scoreCanvas" class="visualizer-canvas"></canvas>
                        <div class="volume-indicator">
                            <div class="volume-level" id="volumeLevel"></div>
                        </div>
                    </div>

                    <!-- 实时信息显示 -->
                    <div class="realtime-info">
                        <div class="current-note-display">
                            <div>
                                <span class="current-note-label">当前音符</span>
                                <div class="current-note-value" id="currentNote">-</div>
                            </div>
                            <div class="current-freq-display" id="currentFreq">0 Hz</div>
                        </div>
                        <div class="current-rating" id="currentRating" style="display: none;">-</div>
                    </div>

                    <!-- 控制面板 -->
                    <div class="control-panel">
                        <button class="control-btn start-btn" id="startBtn" onclick="toggleRecording()">
                            <span>🎤</span> 开始挑战
                        </button>
                        <button class="control-btn stop-btn" id="stopBtn" onclick="stopRecording()" style="display: none;">
                            <span>⏹</span> 结束挑战
                        </button>
                    </div>
                </div>

                <!-- 结果面板 -->
                <div class="result-panel" id="resultPanel">
                    <div class="result-score" id="resultScore">0</div>
                    <div class="result-grade" id="resultGrade">-</div>
                    <div class="result-stats">
                        <div class="result-stat-item">
                            <div class="result-stat-value" id="resultPerfect">0</div>
                            <div class="result-stat-label">Perfect</div>
                        </div>
                        <div class="result-stat-item">
                            <div class="result-stat-value" id="resultGreat">0</div>
                            <div class="result-stat-label">Great</div>
                        </div>
                        <div class="result-stat-item">
                            <div class="result-stat-value" id="resultGood">0</div>
                            <div class="result-stat-label">Good</div>
                        </div>
                        <div class="result-stat-item">
                            <div class="result-stat-value" id="resultMaxCombo">0</div>
                            <div class="result-stat-label">最大连击</div>
                        </div>
                    </div>
                    <div class="result-actions">
                        <button class="result-btn" onclick="retryChallenge()">再来一次</button>
                        <button class="result-btn" onclick="selectNewSong()">换一首歌</button>
                    </div>
                </div>

                <!-- 提示信息 -->
                <div class="tips-section">
                    <div class="tips-title">
                        <span>💡</span> 挑战技巧
                    </div>
                    <div class="tips-list">
                        <div class="tip-item">
                            <span class="tip-icon">🎤</span>
                            <span class="tip-text">在安静的环境中挑战，确保麦克风能清晰捕捉你的声音</span>
                        </div>
                        <div class="tip-item">
                            <span class="tip-icon">🎵</span>
                            <span class="tip-text">跟随标准音轨线（白色虚线）唱准每个音符</span>
                        </div>
                        <div class="tip-item">
                            <span class="tip-icon">🎯</span>
                            <span class="tip-text">误差小于 5Hz 获得 Perfect，小于 15Hz 获得 Great</span>
                        </div>
                        <div class="tip-item">
                            <span class="tip-icon">🔥</span>
                            <span class="tip-text">连续 Perfect 和 Great 可以累积连击加成</span>
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>

    <script>
        // 全局变量
        let pitchDetector = null;
        let visualizer = null;
        let selectedSong = null;
        let audioProcessor = null;
        let isRecording = false;

        // 初始化
        document.addEventListener('DOMContentLoaded', function() {
            console.log('>>> [Karaoke] 页面加载完成');

            try {
                // 检查必要的类是否加载
                if (typeof PitchDetector === 'undefined') {
                    console.error('>>> [Karaoke] PitchDetector 未加载');
                    showNoSongsMessage('系统初始化失败：PitchDetector 未加载');
                    return;
                }
                if (typeof ScoreVisualizer === 'undefined') {
                    console.error('>>> [Karaoke] ScoreVisualizer 未加载');
                    showNoSongsMessage('系统初始化失败：ScoreVisualizer 未加载');
                    return;
                }

                // 初始化音高检测器
                pitchDetector = new PitchDetector();

                // 设置回调
                pitchDetector.onPitchDetected = onPitchDetected;
                pitchDetector.onVolumeChange = onVolumeChange;
                pitchDetector.onError = onDetectorError;

                // 初始化可视化器
                visualizer = new ScoreVisualizer('scoreCanvas');

                console.log('>>> [Karaoke] 初始化成功，开始加载热门歌曲...');

                // 加载热门歌曲
                loadHotSongs();

                // 绑定搜索按钮事件
                document.getElementById('searchBtn').addEventListener('click', function() {
                    console.log('>>> [Karaoke] 搜索按钮被点击');
                    searchSongs();
                });

                console.log('>>> [Karaoke] 事件绑定完成');
            } catch (error) {
                console.error('>>> [Karaoke] 初始化失败:', error);
                showNoSongsMessage('系统初始化失败：' + error.message);
            }
        });

        // 加载热门歌曲
        async function loadHotSongs() {
            try {
                console.log('>>> [Karaoke] 加载热门歌曲...');
                console.log('>>> [Karaoke] contextPath:', contextPath);

                const url = contextPath + '/api/netease/search?keywords=热门&type=1&limit=12';
                console.log('>>> [Karaoke] 请求URL:', url);

                const response = await fetch(url);
                console.log('>>> [Karaoke] 响应状态:', response.status);

                const data = await response.json();
                console.log('>>> [Karaoke] 热门歌曲响应:', data);

                const songs = extractSongsFromResponse(data);
                console.log('>>> [Karaoke] 提取到歌曲数:', songs ? songs.length : 0);

                if (songs && songs.length > 0) {
                    renderSongList(songs);
                } else {
                    showNoSongsMessage('暂无热门歌曲');
                }
            } catch (error) {
                console.error('>>> [Karaoke] 加载热门歌曲失败:', error);
                showNoSongsMessage('加载失败：' + error.message);
            }
        }

        // 搜索歌曲
        async function searchSongs() {
            const keyword = document.getElementById('songSearchInput').value.trim();
            console.log('>>> [Karaoke] 搜索歌曲:', keyword);

            if (!keyword) {
                loadHotSongs();
                return;
            }

            try {
                const url = contextPath + '/api/netease/search?keywords=' + encodeURIComponent(keyword) + '&type=1&limit=20';
                console.log('>>> [Karaoke] 请求URL:', url);

                const response = await fetch(url);
                const data = await response.json();
                console.log('>>> [Karaoke] 搜索响应:', data);

                const songs = extractSongsFromResponse(data);
                if (songs && songs.length > 0) {
                    renderSongList(songs);
                } else {
                    showNoSongsMessage('没有找到相关歌曲，请尝试其他关键词');
                }
            } catch (error) {
                console.error('>>> [Karaoke] 搜索歌曲失败:', error);
                showNoSongsMessage('搜索失败，请稍后重试');
            }
        }

        // 从响应中提取歌曲列表
        function extractSongsFromResponse(data) {
            if (!data) return null;

            // 处理不同返回格式
            // 格式: data.data.result.songs (嵌套格式)
            if (data.code === 200 && data.data) {
                if (data.data.result && data.data.result.songs && Array.isArray(data.data.result.songs)) {
                    return data.data.result.songs;
                }
            }

            // 格式1: data.result.songs
            if (data.code === 200 && data.result && data.result.songs && Array.isArray(data.result.songs)) {
                return data.result.songs;
            }
            // 格式2: data.data.songs
            if (data.code === 200 && data.data && data.data.songs && Array.isArray(data.data.songs)) {
                return data.data.songs;
            }
            // 格式3: data.songs
            if (data.songs && Array.isArray(data.songs)) {
                return data.songs;
            }

            console.log('>>> [Karaoke] 无法识别的数据格式:', data);
            return null;
        }

        // 显示无歌曲消息
        function showNoSongsMessage(message) {
            const container = document.getElementById('songList');
            if (!container) {
                console.error('>>> [Karaoke] songList 元素不存在');
                return;
            }
            container.innerHTML = '<div style="grid-column: 1 / -1; text-align: center; padding: 40px; color: #999;">' +
                (message || '暂无歌曲') + '</div>';
        }

        // 渲染歌曲列表
        function renderSongList(songs) {
            const container = document.getElementById('songList');
            if (!songs || songs.length === 0) {
                showNoSongsMessage('暂无歌曲');
                return;
            }

            container.innerHTML = songs.map(song => {
                // 处理不同的歌曲数据结构
                const songId = song.id || song.songId || 0;
                const songName = song.name || song.title || song.songName || '未知歌曲';

                // 获取封面
                let cover = 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover&image_size=square';
                if (song.al && song.al.picUrl) {
                    cover = song.al.picUrl;
                } else if (song.album && song.album.picUrl) {
                    cover = song.album.picUrl;
                } else if (song.cover) {
                    cover = song.cover;
                }

                // 获取歌手名
                let artistName = '未知歌手';
                if (song.ar && song.ar[0]) {
                    artistName = song.ar[0].name;
                } else if (song.artists && song.artists[0]) {
                    artistName = song.artists[0].name;
                } else if (song.artist) {
                    artistName = song.artist;
                }

                // 确保所有参数都正确转义
                const safeSongName = escapeHtml(songName);
                const safeArtistName = escapeHtml(artistName);
                const safeCover = cover.replace(/'/g, "\\'");

                return '<div class="song-item" data-id="' + songId + '" onclick="selectSong(' + songId + ', \'' + safeSongName + '\', \'' + safeArtistName + '\', \'' + safeCover + '\')">' +
                       '<img class="song-item-cover" src="' + cover + '" alt="' + safeSongName + '" onerror="this.src=\'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=music%20album%20cover&image_size=square\'">' +
                       '<div class="song-item-name">' + safeSongName + '</div>' +
                       '<div class="song-item-artist">' + safeArtistName + '</div>' +
                       '</div>';
            }).join('');
        }

        // 选择歌曲
        async function selectSong(songId, songName, artistName, cover) {
            selectedSong = { id: songId, name: songName, artist: artistName, cover: cover };

            // 更新 UI
            document.querySelectorAll('.song-item').forEach(item => {
                item.classList.remove('selected');
                if (item.getAttribute('data-id') == songId) {
                    item.classList.add('selected');
                }
            });

            document.getElementById('stageSongName').textContent = songName;
            document.getElementById('stageSongArtist').textContent = artistName;
            document.getElementById('stageSongCover').src = cover;

            // 显示 AI 加载动画
            showAILoading();

            // 获取标准音轨（带进度回调）
            const melody = await pitchDetector.fetchStandardMelody(songId, (progress, message) => {
                updateAILoading(progress, message);
            });

            // 隐藏加载动画
            hideAILoading();

            if (melody) {
                visualizer.setStandardLine(melody);
                console.log('>>> [Karaoke] 已选择歌曲:', songName);

                // 应用 AI 调音（如果 PC-B 返回了 aiTuning 参数）
                const aiTuning = pitchDetector.lastAiTuning;
                if (aiTuning) {
                    console.log('>>> [Karaoke] 应用 AI 调音参数:', aiTuning);
                    await applyAITuningToPlayer(aiTuning);
                }
            } else {
                console.log('>>> [Karaoke] 无法获取音轨数据');
            }
        }

        // 应用 AI 调音到播放器
        async function applyAITuningToPlayer(aiTuning) {
            try {
                // 获取音频元素（如果存在）
                const audioEl = document.getElementById('stageAudio') || document.querySelector('audio');

                if (!audioEl) {
                    console.log('>>> [Karaoke] 未找到音频元素，跳过 AI 调音');
                    return;
                }

                // 初始化音频处理器
                if (!audioProcessor) {
                    audioProcessor = new AIAudioProcessor(audioEl);
                    await audioProcessor.init();
                }

                // 应用 AI 调音参数
                await audioProcessor.applyAITuning(aiTuning);

                // 更新 UI 显示
                updateAITuningUI(aiTuning);

            } catch (error) {
                console.error('>>> [Karaoke] 应用 AI 调音失败:', error);
            }
        }

        // 更新 AI 调音 UI
        function updateAITuningUI(aiTuning) {
            const indicator = document.getElementById('aiTuningIndicator');
            if (indicator) {
                indicator.style.display = 'inline-flex';
                const nameEl = indicator.querySelector('.tuning-name');
                if (nameEl) {
                    nameEl.textContent = aiTuning.presetName || aiTuning.name || 'AI 智能调音';
                }
            }

            // 更新均衡器可视化
            const eqVisualizer = document.getElementById('aiEqVisualizer');
            if (eqVisualizer) {
                eqVisualizer.classList.add('active');
                const bars = eqVisualizer.querySelectorAll('.eq-bar');
                if (bars.length >= 3) {
                    const lowHeight = Math.min(100, 50 + (aiTuning.lowGain || 0) * 4);
                    const midHeight = Math.min(100, 50 + (aiTuning.midGain || 0) * 4);
                    const highHeight = Math.min(100, 50 + (aiTuning.highGain || 0) * 4);

                    bars[0].style.height = lowHeight + '%';
                    bars[1].style.height = midHeight + '%';
                    bars[2].style.height = highHeight + '%';
                }
            }
        }

        // 显示 AI 加载动画
        function showAILoading() {
            document.getElementById('aiLoadingOverlay').classList.add('show');
            updateAILoading(0, '正在初始化 AI 引擎...');
        }

        // 更新 AI 加载进度
        function updateAILoading(progress, message) {
            document.getElementById('aiProgressFill').style.width = progress + '%';
            document.getElementById('aiProgressPercent').textContent = Math.round(progress);
            document.getElementById('aiLoadingMessage').textContent = message;

            // 更新步骤状态
            const steps = ['aiStep1', 'aiStep2', 'aiStep3', 'aiStep4', 'aiStep5'];
            const stepThresholds = [20, 40, 60, 80, 95];

            steps.forEach((stepId, index) => {
                const stepEl = document.getElementById(stepId);
                stepEl.classList.remove('active', 'completed');

                if (progress >= stepThresholds[index]) {
                    stepEl.classList.add('completed');
                } else if (progress >= (stepThresholds[index] - 20)) {
                    stepEl.classList.add('active');
                }
            });
        }

        // 隐藏 AI 加载动画
        function hideAILoading() {
            document.getElementById('aiLoadingOverlay').classList.remove('show');
        }

        // 切换录音状态
        async function toggleRecording() {
            if (isRecording) {
                stopRecording();
            } else {
                await startRecording();
            }
        }

        // 全局变量存储录音数据
        let mediaRecorder = null;
        let recordedChunks = [];
        let currentRecordingBlob = null;

        // 开始录音
        async function startRecording() {
            if (!selectedSong) {
                alert('请先选择一首歌曲');
                return;
            }

            // 初始化麦克风
            const success = await pitchDetector.init();
            if (!success) {
                return;
            }

            isRecording = true;
            recordedChunks = [];
            currentRecordingBlob = null;

            // 开始音频录制
            try {
                const stream = pitchDetector.getAudioStream();
                if (stream) {
                    mediaRecorder = new MediaRecorder(stream);
                    mediaRecorder.ondataavailable = (e) => {
                        if (e.data.size > 0) {
                            recordedChunks.push(e.data);
                        }
                    };
                    mediaRecorder.onstop = () => {
                        currentRecordingBlob = new Blob(recordedChunks, { type: 'audio/webm' });
                        console.log('>>> [Karaoke] 录音已保存，大小:', currentRecordingBlob.size, 'bytes');
                    };
                    mediaRecorder.start();
                    console.log('>>> [Karaoke] MediaRecorder 已启动');
                }
            } catch (e) {
                console.error('>>> [Karaoke] 启动录音失败:', e);
            }

            // 更新 UI
            document.getElementById('startBtn').style.display = 'none';
            document.getElementById('stopBtn').style.display = 'flex';
            document.getElementById('resultPanel').classList.remove('show');

            // 重置可视化器
            visualizer.reset();
            visualizer.start();

            // 开始监听
            pitchDetector.startListening();

            console.log('>>> [Karaoke] 开始录音');
        }

        // 停止录音
        function stopRecording() {
            isRecording = false;

            // 停止音频录制
            if (mediaRecorder && mediaRecorder.state !== 'inactive') {
                mediaRecorder.stop();
                console.log('>>> [Karaoke] MediaRecorder 已停止');
            }

            // 停止监听
            pitchDetector.stopListening();
            visualizer.stop();

            // 更新 UI
            document.getElementById('startBtn').style.display = 'flex';
            document.getElementById('stopBtn').style.display = 'none';

            // 显示结果
            showResult();

            // 上报评分
            reportFinalScore();

            console.log('>>> [Karaoke] 停止录音');
        }

        // 音高检测回调
        function onPitchDetected(data) {
            // 更新当前音符显示
            document.getElementById('currentNote').textContent = data.note;
            document.getElementById('currentFreq').textContent = Math.round(data.freq) + ' Hz';

            // 更新评级显示
            const ratingEl = document.getElementById('currentRating');
            if (data.score && data.score.rating !== 'none') {
                ratingEl.style.display = 'block';
                ratingEl.textContent = data.score.rating.toUpperCase();
                ratingEl.className = 'current-rating rating-' + data.score.rating;
            } else {
                ratingEl.style.display = 'none';
            }

            // 添加到可视化器
            visualizer.addPitchPoint(data);
        }

        // 音量变化回调
        function onVolumeChange(volume) {
            const volumeLevel = document.getElementById('volumeLevel');
            const percentage = Math.min(100, volume * 500);
            volumeLevel.style.height = percentage + '%';
        }

        // 错误回调
        function onDetectorError(message) {
            alert(message);
        }

        // 显示结果
        function showResult() {
            const stats = visualizer.getStats();

            document.getElementById('resultScore').textContent = stats.score;
            document.getElementById('resultPerfect').textContent = stats.perfect;
            document.getElementById('resultGreat').textContent = stats.great;
            document.getElementById('resultGood').textContent = stats.good;
            document.getElementById('resultMaxCombo').textContent = stats.maxCombo;

            // 计算等级
            let grade;
            if (stats.score >= 95) grade = '🏆 歌神';
            else if (stats.score >= 85) grade = '⭐ 唱将';
            else if (stats.score >= 70) grade = '🎵 歌手';
            else if (stats.score >= 50) grade = '🎤 爱好者';
            else grade = '💪 新手';

            document.getElementById('resultGrade').textContent = grade;
            document.getElementById('resultPanel').classList.add('show');
        }

        // 上报最终评分
        async function reportFinalScore() {
            const userInfoStr = localStorage.getItem('netease_user_info');
            if (!userInfoStr || !selectedSong) {
                return;
            }

            try {
                const userInfo = JSON.parse(userInfoStr);
                const uid = userInfo.userId || userInfo.id || userInfo.uid;

                const result = await pitchDetector.reportScore(selectedSong.id, uid);
                console.log('>>> [Karaoke] 评分上报结果:', result);

                // 显示结算弹窗 - 检查是否有有效数据（支持多种返回格式）
                if (result && (result.success || result.finalScore !== undefined || result.score !== undefined)) {
                    // PC-B 直接返回数据，不需要 result.data 包装
                    showScoreReport(result);
                } else {
                    console.log('>>> [Karaoke] 评分结果无效，不显示弹窗');
                }
            } catch (error) {
                console.error('>>> [Karaoke] 评分上报失败:', error);
            }
        }

        // 显示结算弹窗
        function showScoreReport(data) {
            console.log('>>> [Karaoke] 显示结算弹窗:', data);

            // 设置分数
            const finalScore = data.finalScore || data.score || 0;
            document.getElementById('modalFinalScore').textContent = Math.round(finalScore);

            // 设置击败率
            const beatPercent = data.beatPercent || data.beatRate || 0;
            document.getElementById('modalBeatPercent').textContent = beatPercent.toFixed(1);

            // 填充排行榜
            const rankList = document.getElementById('modalRankList');
            rankList.innerHTML = '';

            const leaderboard = data.leaderboard || data.topTen || [];
            const currentUserId = data.userId || '';

            leaderboard.forEach((item, index) => {
                const rank = index + 1;
                const userId = item.userId || item.userid || '';
                const score = item.score || 0;
                const isCurrentUser = userId === currentUserId;

                const rankClass = rank === 1 ? 'rank-1' :
                                 rank === 2 ? 'rank-2' :
                                 rank === 3 ? 'rank-3' : 'rank-other';

                const li = document.createElement('li');
                li.className = 'rank-item' + (isCurrentUser ? ' current-user' : '');
                li.innerHTML = '<div class="rank-number ' + rankClass + '">' + rank + '</div>' +
                    '<div class="rank-user">' + (isCurrentUser ? '我' : ('用户' + userId.slice(-4))) + '</div>' +
                    '<div class="rank-score">' + Math.round(score) + '</div>';
                rankList.appendChild(li);
            });

            // 保存到演唱历史
            saveToHistory(data);

            // 显示弹窗
            document.getElementById('scoreModal').classList.add('show');

            // 渲染 AI 音准分析
            setTimeout(() => {
                renderAIAnalysis(data);
            }, 300);
        }

        // 保存演唱历史到 localStorage
        async function saveToHistory(data) {
            try {
                const historyKey = 'karaoke_history';
                let history = JSON.parse(localStorage.getItem(historyKey) || '[]');

                // 构建历史记录对象
                const record = {
                    id: Date.now(),
                    timestamp: new Date().toISOString(),
                    songId: selectedSong ? selectedSong.id : '',
                    songName: selectedSong ? selectedSong.name : '未知歌曲',
                    songArtist: selectedSong ? selectedSong.artist : '',
                    mp3Url: selectedSong ? selectedSong.mp3Url : '',
                    score: data.score || data.finalScore || 0,
                    beatPercent: data.beatPercent || 0,
                    rank: data.rank || 0,
                    keyShift: data.keyShift || data.key_shift || 0,
                    matchedPoints: data.matchedPoints || 0,
                    // 保存 AI 分析数据
                    correctionCurve: data.correctionCurve || [],
                    summary: data.summary || {},
                    // 保存录音数据
                    hasRecording: false,
                    recordingData: null
                };

                // 如果有录音，转换为 base64
                if (currentRecordingBlob && currentRecordingBlob.size > 0) {
                    try {
                        const reader = new FileReader();
                        const base64Promise = new Promise((resolve) => {
                            reader.onloadend = () => resolve(reader.result);
                            reader.readAsDataURL(currentRecordingBlob);
                        });
                        record.recordingData = await base64Promise;
                        record.hasRecording = true;
                        console.log('>>> [Karaoke] 录音已保存到历史记录');
                    } catch (e) {
                        console.error('>>> [Karaoke] 转换录音失败:', e);
                    }
                }

                // 添加到历史记录开头
                history.unshift(record);

                // 最多保存 20 条记录（带录音数据，不能保存太多）
                if (history.length > 20) {
                    history = history.slice(0, 20);
                }

                localStorage.setItem(historyKey, JSON.stringify(history));
                console.log('>>> [Karaoke] 演唱记录已保存:', record.id);
            } catch (e) {
                console.error('>>> [Karaoke] 保存历史记录失败:', e);
            }
        }

        // 渲染 AI 音准分析
        function renderAIAnalysis(data) {
            console.log('>>> [Karaoke] 渲染 AI 音准分析:', data);

            // 从 PC-B 返回的数据中提取对齐数据
            // PC-B 返回格式: { correctionCurve: [...], keyShift, ... }
            let alignedPairs = [];
            let keyShift = 0;

            // 尝试从不同位置获取对齐数据
            if (data.correctionCurve && data.correctionCurve.length > 0) {
                // 转换 correctionCurve 格式到 alignedPairs 格式
                // correctionCurve: [{timeIdx, userNote, targetNote, offset}, ...]
                // alignedPairs: [{time, user_note, target_note}, ...]
                alignedPairs = data.correctionCurve.map((point, index) => {
                    // 打印第一个点查看实际字段名
                    if (index === 0) {
                        console.log('>>> [Karaoke] correctionCurve 第一个点:', point);
                    }
                    return {
                        time: point.timeIdx !== undefined ? point.timeIdx : (point.time !== undefined ? point.time : index),
                        user_note: point.userNote !== undefined ? point.userNote : (point.user_note !== undefined ? point.user_note : 0),
                        target_note: point.targetNote !== undefined ? point.targetNote : (point.target_note !== undefined ? point.target_note : 0)
                    };
                });
                console.log('>>> [Karaoke] 从 correctionCurve 提取数据:', alignedPairs.length, '点');
                console.log('>>> [Karaoke] 第一个转换后的点:', alignedPairs[0]);
            } else if (data.aligned_pairs || data.alignedPairs) {
                alignedPairs = data.aligned_pairs || data.alignedPairs;
            } else if (data.correction_data) {
                alignedPairs = data.correction_data;
            } else if (data.summary && data.summary.alignedPairs) {
                alignedPairs = data.summary.alignedPairs;
            } else if (data.details && data.details.alignedPairs) {
                alignedPairs = data.details.alignedPairs;
            }

            // 尝试从不同位置获取 keyShift
            if (data.keyShift !== undefined) {
                keyShift = data.keyShift;
            } else if (data.key_shift !== undefined) {
                keyShift = data.key_shift;
            } else if (data.summary && data.summary.keyShift !== undefined) {
                keyShift = data.summary.keyShift;
            }

            console.log('>>> [Karaoke] 提取的对齐数据点数:', alignedPairs.length);
            console.log('>>> [Karaoke] 提取的调性偏移:', keyShift);

            if (alignedPairs.length === 0) {
                console.warn('>>> [Karaoke] 无对齐数据，跳过 AI 可视化');
                console.log('>>> [Karaoke] PC-B 返回的完整数据:', JSON.stringify(data, null, 2));
                return;
            }

            // 准备音频选项
            const aiOptions = {};
            if (currentRecordingBlob) {
                aiOptions.userAudioUrl = URL.createObjectURL(currentRecordingBlob);
            }
            // 原唱音轨：优先使用歌曲的 mp3Url，如果没有则尝试网易云外链
            if (selectedSong) {
                if (selectedSong.mp3Url) {
                    aiOptions.targetAudioUrl = selectedSong.mp3Url;
                } else if (selectedSong.id) {
                    // 尝试网易云外链（可能受跨域限制）
                    aiOptions.targetAudioUrl = 'https://music.163.com/song/media/outer/url?id=' + selectedSong.id + '.mp3';
                }
            }

            // 初始化 AI Painter
            const aiPainter = new AIKaraokePainter('aiComparisonCanvas', aiOptions);

            // 渲染对比曲线
            aiPainter.renderComparison(alignedPairs, keyShift);

            console.log('>>> [Karaoke] AI 音准分析渲染完成');
        }

        // 关闭结算弹窗
        function closeScoreModal() {
            document.getElementById('scoreModal').classList.remove('show');
            retryChallenge();
        }

        // 分享成绩
        function shareScore() {
            const score = document.getElementById('modalFinalScore').textContent;
            const beatPercent = document.getElementById('modalBeatPercent').textContent;

            const text = `我在音准挑战中获得了 ${score} 分，击败了全服 ${beatPercent}% 的用户！快来挑战吧！`;

            // 复制到剪贴板
            navigator.clipboard.writeText(text).then(() => {
                alert('成绩已复制到剪贴板，快去分享吧！');
            }).catch(() => {
                alert(text);
            });
        }

        // ============================================
        // AI 歌手化功能
        // ============================================

        let currentVoiceCloneTaskId = null;

        // 开始 AI 歌手化
        async function startVoiceClone() {
            console.log('>>> [Voice Clone] 开始 AI 歌手化');

            if (!currentRecordingBlob || currentRecordingBlob.size === 0) {
                alert('没有找到录音文件，请先完成一次演唱');
                return;
            }

            if (!selectedSong || !selectedSong.id) {
                alert('请先选择一首歌曲');
                return;
            }

            const btn = document.getElementById('voiceCloneBtn');
            btn.disabled = true;
            btn.textContent = '🎭 处理中...';

            try {
                // 显示 AI 加载层
                showVoiceCloneLoading();

                // 构建 FormData
                const formData = new FormData();
                formData.append('file', currentRecordingBlob, 'recording.wav');
                formData.append('songId', selectedSong.id);
                formData.append('userId', 'user_' + Date.now()); // 临时用户ID

                // 发送到后端
                const contextPath = window.contextPath || '';
                const response = await fetch(contextPath + '/api/netease/voice/clone', {
                    method: 'POST',
                    body: formData
                });

                const result = await response.json();
                console.log('>>> [Voice Clone] 提交结果:', result);

                if (result.code === 200 && result.data) {
                    currentVoiceCloneTaskId = result.data.taskId;
                    console.log('>>> [Voice Clone] 任务ID:', currentVoiceCloneTaskId);

                    // 开始轮询任务状态
                    pollVoiceCloneStatus(currentVoiceCloneTaskId);
                } else {
                    throw new Error(result.message || '提交失败');
                }

            } catch (error) {
                console.error('>>> [Voice Clone] 提交任务失败:', error);
                hideVoiceCloneLoading();
                alert('提交任务失败: ' + error.message);
                btn.disabled = false;
                btn.textContent = '🎭 AI 歌手化';
            }
        }

        // 轮询任务状态
        async function pollVoiceCloneStatus(taskId) {
            const maxRetries = 60; // 最多轮询 60 次（约 2 分钟）
            let retries = 0;

            const checkStatus = async () => {
                try {
                    const contextPath = window.contextPath || '';
                    const response = await fetch(contextPath + '/api/netease/voice/clone/status?taskId=' + taskId);
                    const result = await response.json();

                    if (result.code === 200 && result.data) {
                        const status = result.data.status;
                        const progress = result.data.progress || 0;
                        const message = result.data.message || '处理中...';

                        console.log('>>> [Voice Clone] 状态:', status, '进度:', progress);

                        // 更新加载层显示
                        updateVoiceCloneLoading(message, progress);

                        if (status === 'ready' || status === 'completed') {
                            // 任务完成
                            hideVoiceCloneLoading();
                            showVoiceCloneResult(result.data.resultUrl);
                            document.getElementById('voiceCloneBtn').textContent = '✅ 已完成';
                            return;
                        } else if (status === 'failed' || status === 'error') {
                            // 任务失败
                            hideVoiceCloneLoading();
                            alert('AI 歌手化失败: ' + message);
                            document.getElementById('voiceCloneBtn').disabled = false;
                            document.getElementById('voiceCloneBtn').textContent = '🎭 AI 歌手化';
                            return;
                        }
                    }

                    retries++;
                    if (retries < maxRetries) {
                        setTimeout(checkStatus, 2000); // 每 2 秒轮询一次
                    } else {
                        hideVoiceCloneLoading();
                        alert('处理超时，请稍后查看历史记录');
                        document.getElementById('voiceCloneBtn').disabled = false;
                        document.getElementById('voiceCloneBtn').textContent = '🎭 AI 歌手化';
                    }

                } catch (error) {
                    console.error('>>> [Voice Clone] 查询状态失败:', error);
                    retries++;
                    if (retries < maxRetries) {
                        setTimeout(checkStatus, 2000);
                    }
                }
            };

            checkStatus();
        }

        // 显示 AI 歌手化加载层
        function showVoiceCloneLoading() {
            // 复用现有的 AI 加载层
            const loadingHtml = `
                <div id="voiceCloneLoading" class="ai-loading-overlay show">
                    <div class="ai-loading-content">
                        <div class="ai-loading-title">🎭 AI 歌手化</div>
                        <div class="ai-loading-animation">
                            <div class="ai-wave"></div>
                            <div class="ai-wave"></div>
                            <div class="ai-wave"></div>
                        </div>
                        <div class="ai-loading-status" id="voiceCloneStatus">正在上传录音...</div>
                        <div class="ai-loading-progress">
                            <div class="ai-progress-bar" id="voiceCloneProgress" style="width: 0%"></div>
                        </div>
                        <div class="ai-loading-stages">
                            <div class="ai-stage" id="stage1">连接服务器</div>
                            <div class="ai-stage" id="stage2">上传声纹</div>
                            <div class="ai-stage" id="stage3">神经网络计算</div>
                        </div>
                    </div>
                </div>
            `;

            // 如果已存在则移除
            const existing = document.getElementById('voiceCloneLoading');
            if (existing) existing.remove();

            document.body.insertAdjacentHTML('beforeend', loadingHtml);
        }

        // 更新加载层状态
        function updateVoiceCloneLoading(message, progress) {
            const statusEl = document.getElementById('voiceCloneStatus');
            const progressEl = document.getElementById('voiceCloneProgress');

            if (statusEl) statusEl.textContent = message;
            if (progressEl) progressEl.style.width = progress + '%';

            // 更新阶段显示
            const stage1 = document.getElementById('stage1');
            const stage2 = document.getElementById('stage2');
            const stage3 = document.getElementById('stage3');

            if (progress < 30) {
                if (stage1) stage1.classList.add('active');
            } else if (progress < 60) {
                if (stage1) stage1.classList.add('completed');
                if (stage2) stage2.classList.add('active');
            } else {
                if (stage1) stage1.classList.add('completed');
                if (stage2) stage2.classList.add('completed');
                if (stage3) stage3.classList.add('active');
            }
        }

        // 隐藏加载层
        function hideVoiceCloneLoading() {
            const loading = document.getElementById('voiceCloneLoading');
            if (loading) {
                loading.classList.remove('show');
                setTimeout(() => loading.remove(), 300);
            }
        }

        // 显示 AI 歌手化结果
        function showVoiceCloneResult(resultUrl) {
            const resultHtml = `
                <div id="voiceCloneResult" class="voice-clone-result-modal">
                    <div class="voice-clone-result-panel">
                        <button class="voice-clone-close" onclick="closeVoiceCloneResult()">×</button>
                        <div class="voice-clone-result-header">
                            <div class="voice-clone-icon">🎭</div>
                            <h3>AI 歌手化完成</h3>
                            <p>你的声音已经变成了专业歌手的演唱！</p>
                        </div>
                        <div class="voice-clone-player-container">
                            <audio id="voiceCloneAudio" controls class="voice-clone-audio">
                                <source src="${resultUrl}" type="audio/mp3">
                                您的浏览器不支持音频播放
                            </audio>
                        </div>
                        <div class="voice-clone-actions">
                            <button class="voice-clone-download" onclick="downloadVoiceCloneResult('${resultUrl}')">
                                ⬇️ 下载作品
                            </button>
                            <button class="voice-clone-share" onclick="shareVoiceCloneResult()">
                                📤 分享作品
                            </button>
                        </div>
                    </div>
                </div>
            `;

            document.body.insertAdjacentHTML('beforeend', resultHtml);
        }

        // 关闭结果弹窗
        function closeVoiceCloneResult() {
            const modal = document.getElementById('voiceCloneResult');
            if (modal) {
                modal.remove();
            }
        }

        // 下载结果
        function downloadVoiceCloneResult(url) {
            const a = document.createElement('a');
            a.href = url;
            a.download = 'AI_Singer_' + Date.now() + '.mp3';
            a.click();
        }

        // 分享结果
        function shareVoiceCloneResult() {
            const text = '我用 AI 把自己的声音变成了专业歌手的演唱！快来试试吧！';
            navigator.clipboard.writeText(text).then(() => {
                alert('分享文案已复制到剪贴板！');
            });
        }

        // 重试挑战
        function retryChallenge() {
            document.getElementById('resultPanel').classList.remove('show');
            visualizer.reset();

            // 清空画布
            const canvas = document.getElementById('scoreCanvas');
            const ctx = canvas.getContext('2d');
            ctx.clearRect(0, 0, canvas.width, canvas.height);
        }

        // ============================================
        // 演唱历史功能
        // ============================================

        // 显示演唱历史弹窗
        function showHistoryModal() {
            console.log('>>> [Karaoke] 打开演唱历史');
            renderHistoryList();
            document.getElementById('historyModal').classList.add('show');
        }

        // 关闭演唱历史弹窗
        function closeHistoryModal() {
            document.getElementById('historyModal').classList.remove('show');
        }

        // 渲染历史列表
        function renderHistoryList() {
            const container = document.getElementById('historyListContainer');
            const history = JSON.parse(localStorage.getItem('karaoke_history') || '[]');

            if (history.length === 0) {
                container.innerHTML = '<div class="history-empty">暂无演唱记录</div>';
                return;
            }

            container.innerHTML = history.map(record => {
                const date = new Date(record.timestamp);
                const dateStr = date.toLocaleDateString() + ' ' + date.toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'});

                return '\
                    <div class="history-item" onclick="showHistoryDetail(' + record.id + ')">\
                        <div class="history-item-score">\
                            <span>' + Math.round(record.score) + '</span>\
                            <small>分</small>\
                        </div>\
                        <div class="history-item-info">\
                            <div class="history-item-song">' + escapeHtml(record.songName) + '</div>\
                            <div class="history-item-artist">' + escapeHtml(record.songArtist) + '</div>\
                            <div class="history-item-meta">\
                                <span>击败 ' + record.beatPercent.toFixed(1) + '%</span>\
                                <span>排名 ' + record.rank + '</span>\
                                <span>偏移 ' + (record.keyShift > 0 ? '+' : '') + record.keyShift + ' 半音</span>\
                            </div>\
                        </div>\
                        <div class="history-item-date">' + dateStr + '</div>\
                    </div>\
                ';
            }).join('');
        }

        // 显示历史详情
        function showHistoryDetail(recordId) {
            console.log('>>> [Karaoke] 查看历史详情:', recordId);

            const history = JSON.parse(localStorage.getItem('karaoke_history') || '[]');
            const record = history.find(h => h.id === recordId);

            if (!record) {
                console.error('>>> [Karaoke] 未找到历史记录:', recordId);
                return;
            }

            // 填充详情数据
            document.getElementById('detailSongName').textContent = record.songName;
            document.getElementById('detailDate').textContent = new Date(record.timestamp).toLocaleString();
            document.getElementById('detailScore').textContent = Math.round(record.score);
            document.getElementById('detailBeatPercent').textContent = record.beatPercent.toFixed(1);
            document.getElementById('detailRank').textContent = record.rank;
            document.getElementById('detailKeyShift').textContent = (record.keyShift > 0 ? '+' : '') + record.keyShift;

            // 显示详情弹窗
            document.getElementById('historyDetailModal').classList.add('show');

            // 渲染 AI 音准分析图
            setTimeout(() => {
                if (record.correctionCurve && record.correctionCurve.length > 0) {
                    // 准备音频 URL
                    const options = {};
                    if (record.hasRecording && record.recordingData) {
                        options.userAudioUrl = record.recordingData;
                    }
                    // 原唱音轨：优先使用保存的 mp3Url，如果没有则尝试网易云外链
                    if (record.mp3Url) {
                        options.targetAudioUrl = record.mp3Url;
                    } else if (record.songId) {
                        // 尝试网易云外链（可能受跨域限制）
                        options.targetAudioUrl = 'https://music.163.com/song/media/outer/url?id=' + record.songId + '.mp3';
                    }

                    const aiPainter = new AIKaraokePainter('historyAiCanvas', options);
                    const alignedPairs = record.correctionCurve.map((point, index) => ({
                        time: point.timeIdx !== undefined ? point.timeIdx : (point.time !== undefined ? point.time : index),
                        user_note: point.userNote !== undefined ? point.userNote : (point.user_note !== undefined ? point.user_note : 0),
                        target_note: point.targetNote !== undefined ? point.targetNote : (point.target_note !== undefined ? point.target_note : 0)
                    }));
                    aiPainter.renderComparison(alignedPairs, record.keyShift);
                }
            }, 300);
        }

        // 关闭历史详情弹窗
        function closeHistoryDetailModal() {
            document.getElementById('historyDetailModal').classList.remove('show');
        }

        // 选择新歌曲
        function selectNewSong() {
            document.getElementById('resultPanel').classList.remove('show');
            document.getElementById('stageSongName').textContent = '请选择歌曲';
            document.getElementById('stageSongArtist').textContent = '-';
            selectedSong = null;

            document.querySelectorAll('.song-item').forEach(item => {
                item.classList.remove('selected');
            });

            visualizer.reset();
        }

        // HTML 转义
        function escapeHtml(text) {
            const div = document.createElement('div');
            div.textContent = text;
            return div.innerHTML;
        }

        // 回车搜索
        document.getElementById('songSearchInput').addEventListener('keypress', function(e) {
            if (e.key === 'Enter') {
                searchSongs();
            }
        });
    </script>

    <!-- AI 加载动画 -->
    <div id="aiLoadingOverlay" class="ai-loading-overlay">
        <div class="ai-loading-content">
            <div class="ai-loading-icon"></div>
            <div class="ai-loading-title">
                <span>🤖</span>
                AI 实验室
                <span class="ai-badge">BETA</span>
            </div>
            <div class="ai-loading-message" id="aiLoadingMessage">正在初始化 AI 引擎...</div>
            <div class="ai-progress-bar">
                <div class="ai-progress-fill" id="aiProgressFill" style="width: 0%"></div>
            </div>
            <div class="ai-progress-text"><span id="aiProgressPercent">0</span>%</div>
            <div class="ai-loading-steps">
                <div class="ai-step" id="aiStep1">
                    <div class="ai-step-icon">1</div>
                    <span>连接 AI 服务器</span>
                </div>
                <div class="ai-step" id="aiStep2">
                    <div class="ai-step-icon">2</div>
                    <span>下载音频文件</span>
                </div>
                <div class="ai-step" id="aiStep3">
                    <div class="ai-step-icon">3</div>
                    <span>分离人声轨道</span>
                </div>
                <div class="ai-step" id="aiStep4">
                    <div class="ai-step-icon">4</div>
                    <span>追踪音高频率</span>
                </div>
                <div class="ai-step" id="aiStep5">
                    <div class="ai-step-icon">5</div>
                    <span>生成 MIDI 地图</span>
                </div>
            </div>
        </div>
    </div>

    <!-- 结算弹窗 -->
    <div id="scoreModal" class="score-modal">
        <div class="score-report">
            <!-- 关闭按钮 -->
            <button class="score-modal-close" onclick="closeScoreModal()" title="关闭">×</button>

            <!-- 分数圆圈 -->
            <div class="score-circle">
                <div class="score-value" id="modalFinalScore">0</div>
                <div class="score-label">分</div>
            </div>

            <!-- 击败率 -->
            <div class="beat-text">
                🎉 恭喜！你击败了全服 <strong id="modalBeatPercent">0</strong>% 的用户！
            </div>

            <!-- AI 音准分析画布 -->
            <div class="ai-analysis-section">
                <div class="ai-analysis-title">
                    <span class="ai-icon">🎵</span>
                    AI 音准分析
                    <span class="ai-badge">AI POWERED</span>
                </div>
                <div class="ai-canvas-container">
                    <canvas id="aiComparisonCanvas" width="800" height="250"></canvas>
                </div>
                <div class="ai-legend">
                    <div class="legend-item">
                        <span class="legend-line" style="background: #ff4d4f; border-style: dashed;"></span>
                        <span>你的演唱</span>
                    </div>
                    <div class="legend-item">
                        <span class="legend-line" style="background: #52c41a; box-shadow: 0 0 8px #52c41a;"></span>
                        <span>AI 修正</span>
                    </div>
                </div>
            </div>

            <!-- 排行榜 -->
            <div class="rank-section">
                <div class="rank-title">
                    🏆 全服高分榜
                </div>
                <ul class="rank-list" id="modalRankList">
                    <!-- 由 JS 填充 -->
                </ul>
            </div>

            <!-- 操作按钮 -->
            <div class="modal-actions">
                <button class="modal-btn modal-btn-primary" onclick="closeScoreModal()">
                    再次挑战
                </button>
                <button class="modal-btn modal-btn-secondary" onclick="shareScore()">
                    分享成绩
                </button>
                <button class="modal-btn modal-btn-ai" onclick="startVoiceClone()" id="voiceCloneBtn">
                    🎭 AI 歌手化
                </button>
            </div>
        </div>
    </div>

    <!-- 演唱历史弹窗 -->
    <div id="historyModal" class="history-modal">
        <div class="history-panel">
            <button class="history-modal-close" onclick="closeHistoryModal()" title="关闭">×</button>

            <div class="history-header">
                <h2>🎵 演唱历史</h2>
                <p>查看你过去的音准分析记录</p>
            </div>

            <!-- 历史列表 -->
            <div class="history-list-container" id="historyListContainer">
                <div class="history-empty">暂无演唱记录</div>
            </div>
        </div>
    </div>

    <!-- 历史详情弹窗 -->
    <div id="historyDetailModal" class="history-modal">
        <div class="history-panel detail-panel">
            <button class="history-modal-close" onclick="closeHistoryDetailModal()" title="关闭">×</button>

            <div class="history-detail-header">
                <h3 id="detailSongName">歌曲名</h3>
                <p id="detailDate">日期</p>
            </div>

            <div class="history-detail-score">
                <div class="detail-score-circle">
                    <span id="detailScore">0</span>
                    <small>分</small>
                </div>
                <div class="detail-stats">
                    <div>击败 <span id="detailBeatPercent">0</span>% 用户</div>
                    <div>排名: 第 <span id="detailRank">0</span> 名</div>
                    <div>调性偏移: <span id="detailKeyShift">0</span> 半音</div>
                </div>
            </div>

            <!-- AI 音准分析图 -->
            <div class="ai-analysis-section">
                <div class="ai-analysis-title">
                    <span class="ai-icon">🎵</span>
                    AI 音准分析
                    <span class="ai-badge">AI POWERED</span>
                </div>
                <div class="ai-canvas-container">
                    <canvas id="historyAiCanvas" width="800" height="250"></canvas>
                </div>
                <div class="ai-legend">
                    <div class="legend-item">
                        <span class="legend-line" style="background: #ff4d4f; border-style: dashed;"></span>
                        <span>你的演唱</span>
                    </div>
                    <div class="legend-item">
                        <span class="legend-line" style="background: #52c41a; box-shadow: 0 0 8px #52c41a;"></span>
                        <span>AI 修正</span>
                    </div>
                </div>
            </div>

            <div class="modal-actions">
                <button class="modal-btn modal-btn-secondary" onclick="closeHistoryDetailModal()">
                    返回列表
                </button>
                <button class="modal-btn modal-btn-primary" onclick="closeHistoryDetailModal(); closeHistoryModal();">
                    再次挑战
                </button>
            </div>
        </div>
    </div>
</body>
</html>

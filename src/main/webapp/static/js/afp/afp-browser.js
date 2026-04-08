/**
 * 浏览器兼容的音频指纹提取模块
 * 基于网易云 AFP (Audio Fingerprint) WASM 模块
 * 
 * 注意：此模块依赖于 afp.wasm.js 和 afp.js
 */

// 等待 AFP 模块加载完成
let afpReady = false;
let afpReadyPromise = null;

// 初始化 AFP 模块
function initAFP() {
    if (afpReadyPromise) return afpReadyPromise;
    
    afpReadyPromise = new Promise((resolve, reject) => {
        // 检查 GenerateFP 是否已定义
        if (typeof GenerateFP === 'function') {
            console.log('[AFP] Module already loaded');
            afpReady = true;
            resolve();
            return;
        }
        
        // 等待模块加载
        let attempts = 0;
        const maxAttempts = 50; // 最多等待 5 秒
        
        const checkInterval = setInterval(() => {
            attempts++;
            
            if (typeof GenerateFP === 'function') {
                clearInterval(checkInterval);
                console.log('[AFP] Module loaded successfully');
                afpReady = true;
                resolve();
            } else if (attempts >= maxAttempts) {
                clearInterval(checkInterval);
                reject(new Error('AFP module failed to load after 5 seconds'));
            }
        }, 100);
    });
    
    return afpReadyPromise;
}

/**
 * 生成音频指纹
 * @param {Float32Array} audioData - 音频数据（8kHz 采样率，单声道）
 * @returns {Promise<string>} - 音频指纹字符串
 */
async function GenerateFPWrapper(audioData) {
    await initAFP();
    
    // 调用全局的 GenerateFP 函数
    return await GenerateFP(audioData);
}

/**
 * 从音频文件提取指纹
 * @param {Blob|File} audioBlob - 音频文件
 * @param {number} duration - 需要提取的时长（秒）
 * @returns {Promise<string>} - 音频指纹字符串
 */
async function extractFingerprintFromAudio(audioBlob, duration = 10) {
    // 创建 AudioContext（8kHz 采样率）
    const audioContext = new AudioContext({ sampleRate: 8000 });

    try {
        // 读取音频数据
        const arrayBuffer = await audioBlob.arrayBuffer();
        const audioBuffer = await audioContext.decodeAudioData(arrayBuffer);

        // 获取单声道数据
        const channelData = audioBuffer.getChannelData(0);

        // 截取指定时长的数据
        const samplesNeeded = Math.min(duration * 8000, channelData.length);
        const sampleBuffer = new Float32Array(channelData.subarray(0, samplesNeeded));

        // 生成指纹
        const fingerprint = await GenerateFPWrapper(sampleBuffer);

        return fingerprint;
    } finally {
        await audioContext.close();
    }
}

// 导出函数
window.AFP = {
    init: initAFP,
    generateFP: GenerateFPWrapper,
    extractFingerprint: extractFingerprintFromAudio,
    isReady: () => afpReady
};

console.log('[AFP] Browser module loaded, waiting for WASM...');

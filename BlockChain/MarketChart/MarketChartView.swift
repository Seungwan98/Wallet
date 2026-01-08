//
//  MarketChartView.swift
//  BlockChain
//
//  Created by 양승완 on 1/7/26.
//

import SwiftUI
import Foundation
import BigInt

struct MarketChartView: View {

  @StateObject private var vm = MarketChartViewModel()

  var body: some View {
    ZStack {
      AppColor.background
        .ignoresSafeArea()

      ScrollView {
        VStack(spacing: 20) {
          header
          assetSelector
          portfolioNotice
          chartCard
          marketList
          Spacer(minLength: 12)
        }
        .padding(.horizontal)
      }
    }
    .task {
      await vm.loadPortfolioAssets()
      await vm.loadSummary()
    }
    .task(id: vm.chartKey) {
      await vm.loadChart()
    }
  }

  private var header: some View {
    HStack {
      Text("시세")
        .font(.title2)
        .foregroundColor(.white)

      Spacer()

      Button {
        Task {
          await vm.refresh()
        }
      } label: {
        Image(systemName: "arrow.clockwise")
          .font(.title3)
          .foregroundColor(.white)
      }
    }
  }

  private var assetSelector: some View {
    ScrollView(.horizontal, showsIndicators: false) {
      HStack(spacing: 12) {
        ForEach(vm.assets) { asset in
          Button {
            withAnimation(.easeInOut(duration: 0.2)) {
              vm.selectedAsset = asset
            }
          } label: {
            AssetChip(asset: asset, isSelected: asset.id == vm.selectedAsset.id)
          }
          .buttonStyle(.plain)
        }
      }
      .padding(.vertical, 4)
    }
  }

  private var portfolioNotice: some View {
    Group {
      if let notice = vm.portfolioNotice {
        Text(notice)
          .font(.caption)
          .foregroundColor(.gray)
          .frame(maxWidth: .infinity, alignment: .leading)
      }
    }
  }

  private var chartCard: some View {
    VStack(alignment: .leading, spacing: 16) {
      HStack(alignment: .top, spacing: 12) {
        VStack(alignment: .leading, spacing: 6) {
          Text(vm.assetTitle)
            .font(.subheadline)
            .foregroundColor(.gray)

          Text(vm.latestPriceText)
            .font(.system(size: 30, weight: .bold))
            .foregroundColor(.white)
        }

        Spacer()

        VStack(alignment: .trailing, spacing: 6) {
          Text(vm.changeText)
            .font(.subheadline)
            .foregroundColor(vm.changeColor)

          Text(vm.rangeText)
            .font(.caption)
            .foregroundColor(.gray)
        }
      }

      Picker("Range", selection: $vm.selectedRange) {
        ForEach(MarketChartRange.allCases) { range in
          Text(range.label).tag(range)
        }
      }
      .pickerStyle(.segmented)

      ZStack {
        if vm.isLoadingChart {
          ProgressView()
            .tint(AppColor.primary)
        } else if let errorMessage = vm.errorMessage {
          Text(errorMessage)
            .font(.caption)
            .foregroundColor(.gray)
        } else {
          LineChart(points: vm.priceValues, lineColor: AppColor.primary)
            .frame(height: 220)
        }
      }
      .frame(height: 220)

      HStack {
        Text(vm.minPriceText)
          .font(.caption)
          .foregroundColor(.gray)

        Spacer()

        Text(vm.maxPriceText)
          .font(.caption)
          .foregroundColor(.gray)
      }

      HStack {
        VStack(alignment: .leading, spacing: 4) {
          Text("시가총액")
            .font(.caption)
            .foregroundColor(.gray)
          Text(vm.marketCapText)
            .font(.subheadline)
            .foregroundColor(.white)
        }

        Spacer()

        VStack(alignment: .trailing, spacing: 4) {
          Text("거래량")
            .font(.caption)
            .foregroundColor(.gray)
          Text(vm.volumeText)
            .font(.subheadline)
            .foregroundColor(.white)
        }
      }
    }
    .padding()
    .background(AppColor.card)
    .cornerRadius(16)
  }

  private var marketList: some View {
  
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Text("마켓")
          .font(.headline)
          .foregroundColor(.white)

        Spacer()

        if vm.isLoadingSummary {
          ProgressView()
            .tint(AppColor.primary)
        }
      }

      ForEach(vm.assets) { asset in
        let summary = vm.summary(for: asset)
        let holdingText = vm.holdingText(for: asset.id)
        MarketSummaryRow(
          summary: summary,
          holdingText: holdingText,
          isSelected: asset.id == vm.selectedAsset.id
        )
          .onTapGesture {
            withAnimation(.easeInOut(duration: 0.2)) {
              vm.selectedAsset = asset
            }
          }
      }
    }
  }
}

struct AssetChip: View {

  let asset: MarketAsset
  let isSelected: Bool

  var body: some View {
    HStack(spacing: 8) {
      AsyncImage(url: asset.imageURL) { image in
        image.resizable()
      } placeholder: {
        Circle().fill(AppColor.card)
      }
      .frame(width: 18, height: 18)
      .clipShape(Circle())

      Text(asset.symbol.uppercased())
        .font(.caption)
        .foregroundColor(.white)
    }
    .padding(.horizontal, 12)
    .padding(.vertical, 8)
    .background(isSelected ? AppColor.primary.opacity(0.25) : AppColor.card)
    .overlay(
      Capsule()
        .stroke(isSelected ? AppColor.primary : Color.clear, lineWidth: 1)
    )
    .clipShape(Capsule())
  }
}

struct MarketSummaryRow: View {

  let summary: MarketSummary
  let holdingText: String?
  let isSelected: Bool

  var body: some View {
    HStack(spacing: 12) {
      AsyncImage(url: summary.imageURL) { image in
        image.resizable()
      } placeholder: {
        Circle().fill(AppColor.card)
      }
      .frame(width: 32, height: 32)
      .clipShape(Circle())

      VStack(alignment: .leading, spacing: 4) {
        Text(summary.name)
          .font(.subheadline)
          .foregroundColor(.white)

        Text(summary.symbol.uppercased())
          .font(.caption)
          .foregroundColor(.gray)

        if let holdingText = holdingText {
          Text("보유 \(holdingText)")
            .font(.caption2)
            .foregroundColor(.gray)
        }
      }

      Spacer()

      VStack(alignment: .trailing, spacing: 4) {
        Text(summary.formattedPrice)
          .font(.subheadline)
          .foregroundColor(.white)

        Text(summary.changeText)
          .font(.caption)
          .foregroundColor(summary.changeColor)
      }

      Sparkline(points: summary.sparkline, lineColor: summary.changeColor)
        .frame(width: 80, height: 32)
    }
    .padding()
    .background(isSelected ? AppColor.card.opacity(0.85) : AppColor.card)
    .cornerRadius(14)
    .overlay(
      RoundedRectangle(cornerRadius: 14)
        .stroke(isSelected ? AppColor.primary.opacity(0.6) : Color.clear, lineWidth: 1)
    )
  }
}

struct LineChart: View {

  let points: [Double]
  let lineColor: Color

  var body: some View {
    GeometryReader { proxy in
      let size = proxy.size
      let normalized = normalizedPoints(in: size)

      if normalized.count > 1 {
        let linePath = buildLinePath(points: normalized)
        let areaPath = buildAreaPath(points: normalized, height: size.height)

        ZStack {
          areaPath
            .fill(
              LinearGradient(
                colors: [lineColor.opacity(0.35), .clear],
                startPoint: .top,
                endPoint: .bottom
              )
            )

          linePath
            .stroke(
              LinearGradient(
                colors: [lineColor, lineColor.opacity(0.6)],
                startPoint: .leading,
                endPoint: .trailing
              ),
              style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
            )
        }
      }
    }
  }

  private func normalizedPoints(in size: CGSize) -> [CGPoint] {
    guard let minValue = points.min(),
          let maxValue = points.max(),
          points.count > 1 else {
      return []
    }

    let range = max(maxValue - minValue, 1e-9)
    let stepX = size.width / CGFloat(points.count - 1)

    return points.enumerated().map { index, value in
      let x = CGFloat(index) * stepX
      let y = size.height * (1 - CGFloat((value - minValue) / range))
      return CGPoint(x: x, y: y)
    }
  }

  private func buildLinePath(points: [CGPoint]) -> Path {
    var path = Path()
    guard let first = points.first else { return path }

    path.move(to: first)
    for point in points.dropFirst() {
      path.addLine(to: point)
    }
    return path
  }

  private func buildAreaPath(points: [CGPoint], height: CGFloat) -> Path {
    var path = buildLinePath(points: points)
    guard let first = points.first,
          let last = points.last else {
      return path
    }

    path.addLine(to: CGPoint(x: last.x, y: height))
    path.addLine(to: CGPoint(x: first.x, y: height))
    path.closeSubpath()
    return path
  }
}

struct Sparkline: View {

  let points: [Double]
  let lineColor: Color

  var body: some View {
    GeometryReader { proxy in
      let size = proxy.size
      let normalized = normalizedPoints(in: size)

      if normalized.count > 1 {
        Path { path in
          guard let first = normalized.first else { return }
          path.move(to: first)
          for point in normalized.dropFirst() {
            path.addLine(to: point)
          }
        }
        .stroke(lineColor, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
      }
    }
  }

  private func normalizedPoints(in size: CGSize) -> [CGPoint] {
    guard let minValue = points.min(),
          let maxValue = points.max(),
          points.count > 1 else {
      return []
    }

    let range = max(maxValue - minValue, 1e-9)
    let stepX = size.width / CGFloat(points.count - 1)

    return points.enumerated().map { index, value in
      let x = CGFloat(index) * stepX
      let y = size.height * (1 - CGFloat((value - minValue) / range))
      return CGPoint(x: x, y: y)
    }
  }
}

@MainActor
final class MarketChartViewModel: ObservableObject {

  @Published var points: [PricePoint] = []
  @Published var isLoadingChart = false
  @Published var isLoadingSummary = false
  @Published var errorMessage: String?
  @Published var selectedRange: MarketChartRange = .week
  @Published var selectedAsset: MarketAsset
  @Published var assets: [MarketAsset]
  @Published var summaries: [MarketSummary] = []
  @Published var holdings: [String: Decimal] = [:]
  @Published var portfolioNotice: String?
  @Published var latestMarketCap: Double?
  @Published var latestVolume: Double?

  let vsCurrency: String
  private let service = MarketChartService()
  private let priceFormatter: NumberFormatter
  private let balanceFormatter: NumberFormatter
  private let currencySymbol: String
  private let walletManager = TWWalletManager()
  private let portfolioChains = ChainConfig.walletChains

  init(assetId: String = "ethereum", vsCurrency: String = "krw") {
    let assetList = MarketAsset.defaults
    self.assets = assetList
    self.selectedAsset = assetList.first { $0.id == assetId } ?? assetList.first!
    self.vsCurrency = vsCurrency

    let formatter = NumberFormatter()
    formatter.numberStyle = .currency
    formatter.currencyCode = vsCurrency.uppercased()
    formatter.maximumFractionDigits = vsCurrency.lowercased() == "krw" ? 0 : 2
    self.priceFormatter = formatter
    self.currencySymbol = formatter.currencySymbol

    let balanceFormatter = NumberFormatter()
    balanceFormatter.numberStyle = .decimal
    balanceFormatter.maximumFractionDigits = 6
    balanceFormatter.minimumFractionDigits = 0
    self.balanceFormatter = balanceFormatter
  }

  var chartKey: ChartKey {
    ChartKey(assetId: selectedAsset.id, range: selectedRange)
  }

  func refresh() async {
    await loadPortfolioAssets()
    async let summaryTask = loadSummary()
    async let chartTask = loadChart()
    _ = await (summaryTask, chartTask)
  }

  func loadPortfolioAssets() async {
    portfolioNotice = nil

    guard walletManager.walletExists(),
          let wallet = try? walletManager.loadWallet() else {
      applyFallbackAssets(notice: "지갑을 찾지 못해 기본 시세를 표시합니다.")
      return
    }

    let chainMap = Dictionary(uniqueKeysWithValues: portfolioChains.map { ($0.chainId, $0.rpcURL) })

    async let nativeTask = fetchChainBalances(address: wallet.address, chains: portfolioChains)
    async let tokenTask = fetchTokenBalances(
      address: wallet.address,
      tokens: ERC20TokenConfig.defaults,
      chainMap: chainMap
    )

    let balances = await nativeTask
    let tokenBalances = await tokenTask
    var holdingsByAsset: [String: Decimal] = [:]

    for balance in balances {
      guard let asset = MarketAsset.asset(forSymbol: balance.chain.symbol) else { continue }
      let amount = hexToDecimal(balance.rawHex, decimals: 18)
      if amount > 0 {
        holdingsByAsset[asset.id, default: 0] += amount
      }
    }

    for token in tokenBalances {
      let amount = hexToDecimal(token.rawHex, decimals: token.decimals)
      if amount > 0 {
        holdingsByAsset[token.assetId, default: 0] += amount
      }
    }

    guard holdingsByAsset.isEmpty == false else {
      applyFallbackAssets(notice: "보유 자산을 찾지 못해 기본 시세를 표시합니다.")
      return
    }

    holdings = holdingsByAsset
    assets = MarketAsset.defaults.filter { holdingsByAsset[$0.id] != nil }
    if assets.isEmpty {
      assets = MarketAsset.defaults
    }

    if assets.contains(selectedAsset) == false,
       let firstAsset = assets.first {
      selectedAsset = firstAsset
    }
  }

  func loadSummary() async {
    isLoadingSummary = true
    guard assets.isEmpty == false else {
      summaries = []
      isLoadingSummary = false
      return
    }
    do {
      let result = try await service.fetchMarketSummaries(
        assetIds: assets.map { $0.id },
        vsCurrency: vsCurrency
      )
      summaries = result
    } catch {
      summaries = []
    }
    isLoadingSummary = false
  }

  func loadChart() async {
    isLoadingChart = true
    errorMessage = nil

    do {
      let data = try await service.fetchMarketChart(
        assetId: selectedAsset.id,
        vsCurrency: vsCurrency,
        days: selectedRange.days
      )

      if data.prices.isEmpty {
        points = []
        latestMarketCap = nil
        latestVolume = nil
        errorMessage = "시세 데이터를 불러올 수 없습니다."
      } else {
        points = data.prices
        latestMarketCap = data.marketCaps.last?.value
        latestVolume = data.volumes.last?.value
      }
    } catch {
      points = []
      latestMarketCap = nil
      latestVolume = nil
      errorMessage = "시세 데이터를 불러올 수 없습니다."
    }

    isLoadingChart = false
  }

  func summary(for asset: MarketAsset) -> MarketSummary {
    summaries.first { $0.id == asset.id } ?? MarketSummary.placeholder(asset: asset, formatter: priceFormatter)
  }

  func holdingText(for assetId: String) -> String? {
    guard let amount = holdings[assetId], amount > 0 else { return nil }
    return balanceFormatter.string(from: NSDecimalNumber(decimal: amount))
  }

  var priceValues: [Double] {
    points.map(\.price)
  }

  var assetTitle: String {
    selectedAsset.name
  }

  var latestPriceText: String {
    guard let latest = points.last?.price else { return "--" }
    return formatPrice(latest)
  }

  var minPriceText: String {
    guard let minValue = points.map(\.price).min() else { return "저가 --" }
    return "저가 \(formatPrice(minValue))"
  }

  var maxPriceText: String {
    guard let maxValue = points.map(\.price).max() else { return "고가 --" }
    return "고가 \(formatPrice(maxValue))"
  }

  var changeText: String {
    guard let first = points.first?.price,
          let last = points.last?.price,
          first > 0 else {
      return "--"
    }

    let percent = ((last - first) / first) * 100
    let sign = percent >= 0 ? "+" : ""
    return "\(sign)\(String(format: "%.2f", percent))%"
  }

  var changeColor: Color {
    guard let first = points.first?.price,
          let last = points.last?.price else {
      return .gray
    }
    return last >= first ? AppColor.positive : AppColor.negative
  }

  var rangeText: String {
    "\(selectedRange.label) 변동"
  }

  var marketCapText: String {
    guard let value = latestMarketCap else { return "--" }
    return formatCompact(value)
  }

  var volumeText: String {
    guard let value = latestVolume else { return "--" }
    return formatCompact(value)
  }

  private func formatPrice(_ value: Double) -> String {
    priceFormatter.string(from: NSNumber(value: value)) ?? "\(value)"
  }

  private func formatCompact(_ value: Double) -> String {
    let absValue = abs(value)
    let (divisor, suffix): (Double, String) = {
      if absValue >= 1_000_000_000_000 { return (1_000_000_000_000, "T") }
      if absValue >= 1_000_000_000 { return (1_000_000_000, "B") }
      if absValue >= 1_000_000 { return (1_000_000, "M") }
      if absValue >= 1_000 { return (1_000, "K") }
      return (1, "")
    }()

    let number = value / divisor
    let formatted: String
    if number >= 100 {
      formatted = String(format: "%.0f", number)
    } else {
      formatted = String(format: "%.1f", number)
    }
    return "\(currencySymbol)\(formatted)\(suffix)"
  }

  private func applyFallbackAssets(notice: String) {
    portfolioNotice = notice
    holdings = [:]
    assets = MarketAsset.defaults
    if assets.contains(selectedAsset) == false,
       let firstAsset = assets.first {
      selectedAsset = firstAsset
    }
  }

  private func fetchChainBalances(
    address: String,
    chains: [ChainConfig]
  ) async -> [ChainBalanceResult] {
    await withTaskGroup(of: ChainBalanceResult?.self) { group in
      for chain in chains {
        group.addTask {
          let rpc = EthereumRPC(rpcURL: chain.rpcURL)
          let balance = try? await rpc.getBalance(address: address)
          return ChainBalanceResult(chain: chain, rawHex: balance ?? "0x0")
        }
      }

      var results: [ChainBalanceResult] = []
      for await result in group {
        if let result {
          results.append(result)
        }
      }
      return results
    }
  }

  private func fetchTokenBalances(
    address: String,
    tokens: [ERC20TokenConfig],
    chainMap: [Int: String]
  ) async -> [TokenBalanceResult] {
    await withTaskGroup(of: TokenBalanceResult?.self) { group in
      for token in tokens {
        guard let rpcURL = chainMap[token.chainId] else { continue }
        group.addTask {
          let rpc = EthereumRPC(rpcURL: rpcURL)
          let balance = try? await rpc.getERC20Balance(
            tokenContract: token.contractAddress,
            walletAddress: address
          )
          return TokenBalanceResult(
            assetId: token.assetId,
            rawHex: balance ?? "0x0",
            decimals: token.decimals
          )
        }
      }

      var results: [TokenBalanceResult] = []
      for await result in group {
        if let result {
          results.append(result)
        }
      }
      return results
    }
  }

  private func hexToDecimal(_ hex: String, decimals: Int) -> Decimal {
    let cleanHex = hex.hasPrefix("0x") ? String(hex.dropFirst(2)) : hex
    let wei = BigUInt(cleanHex, radix: 16) ?? 0
    let decimalValue = Decimal(string: wei.description) ?? 0
    return decimalValue / pow10(decimals)
  }

  private func pow10(_ n: Int) -> Decimal {
    var result = Decimal(1)
    for _ in 0..<n {
      result *= 10
    }
    return result
  }
}

struct ChainBalanceResult {
  let chain: ChainConfig
  let rawHex: String
}

struct TokenBalanceResult {
  let assetId: String
  let rawHex: String
  let decimals: Int
}

struct PricePoint: Identifiable {
  let id = UUID()
  let date: Date
  let price: Double
}

struct ChartPoint: Identifiable {
  let id = UUID()
  let date: Date
  let value: Double
}

struct MarketChartData {
  let prices: [PricePoint]
  let marketCaps: [ChartPoint]
  let volumes: [ChartPoint]
}

struct MarketAsset: Identifiable, Equatable {
  let id: String
  let name: String
  let symbol: String
  let imageURL: URL?

  static let defaults: [MarketAsset] = [
    MarketAsset(id: "ethereum", name: "Ethereum", symbol: "ETH", imageURL: URL(string: "https://assets.coingecko.com/coins/images/279/large/ethereum.png")),
    MarketAsset(id: "bitcoin", name: "Bitcoin", symbol: "BTC", imageURL: URL(string: "https://assets.coingecko.com/coins/images/1/large/bitcoin.png")),
    MarketAsset(id: "solana", name: "Solana", symbol: "SOL", imageURL: URL(string: "https://assets.coingecko.com/coins/images/4128/large/solana.png")),
    MarketAsset(id: "matic-network", name: "Polygon", symbol: "MATIC", imageURL: URL(string: "https://assets.coingecko.com/coins/images/4713/large/matic-token-icon.png")),
    MarketAsset(id: "tether", name: "Tether", symbol: "USDT", imageURL: URL(string: "https://assets.coingecko.com/coins/images/325/large/Tether.png")),
    MarketAsset(id: "usd-coin", name: "USD Coin", symbol: "USDC", imageURL: URL(string: "https://assets.coingecko.com/coins/images/6319/large/usdc.png")),
    MarketAsset(id: "dai", name: "Dai", symbol: "DAI", imageURL: URL(string: "https://assets.coingecko.com/coins/images/9956/large/4943.png"))
  ]

  static func asset(forSymbol symbol: String) -> MarketAsset? {
    lookupBySymbol[symbol.uppercased()]
  }

  private static let lookupBySymbol: [String: MarketAsset] = {
    var map: [String: MarketAsset] = [:]
    for asset in defaults {
      map[asset.symbol.uppercased()] = asset
    }
    return map
  }()
}

struct ERC20TokenConfig: Identifiable {
  let id: String
  let assetId: String
  let symbol: String
  let name: String
  let contractAddress: String
  let decimals: Int
  let chainId: Int

  static let defaults: [ERC20TokenConfig] = [
    // Ethereum Mainnet
    ERC20TokenConfig(
      id: "ethereum-usdt",
      assetId: "tether",
      symbol: "USDT",
      name: "Tether",
      contractAddress: "0xdAC17F958D2ee523a2206206994597C13D831ec7",
      decimals: 6,
      chainId: 1
    ),
    ERC20TokenConfig(
      id: "ethereum-usdc",
      assetId: "usd-coin",
      symbol: "USDC",
      name: "USD Coin",
      contractAddress: "0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48",
      decimals: 6,
      chainId: 1
    ),
    ERC20TokenConfig(
      id: "ethereum-dai",
      assetId: "dai",
      symbol: "DAI",
      name: "Dai",
      contractAddress: "0x6B175474E89094C44Da98b954EedeAC495271d0F",
      decimals: 18,
      chainId: 1
    ),

    // Arbitrum
    ERC20TokenConfig(
      id: "arbitrum-usdt",
      assetId: "tether",
      symbol: "USDT",
      name: "Tether",
      contractAddress: "0xFD086bC7CD5C481DCC9C85ebE478A1C0b69FCbb9",
      decimals: 6,
      chainId: 42161
    ),
    ERC20TokenConfig(
      id: "arbitrum-usdc",
      assetId: "usd-coin",
      symbol: "USDC",
      name: "USD Coin",
      contractAddress: "0xFF970A61A04b1cA14834A43f5de4533eBDDB5CC8",
      decimals: 6,
      chainId: 42161
    ),
    ERC20TokenConfig(
      id: "arbitrum-dai",
      assetId: "dai",
      symbol: "DAI",
      name: "Dai",
      contractAddress: "0xDA10009cBd5D07dd0CeCc66161FC93D7c9000da1",
      decimals: 18,
      chainId: 42161
    ),

    // Optimism
    ERC20TokenConfig(
      id: "optimism-usdt",
      assetId: "tether",
      symbol: "USDT",
      name: "Tether",
      contractAddress: "0x94b008aA00579c1307B0EF2c499aD98a8ce58e58",
      decimals: 6,
      chainId: 10
    ),
    ERC20TokenConfig(
      id: "optimism-usdc",
      assetId: "usd-coin",
      symbol: "USDC",
      name: "USD Coin",
      contractAddress: "0x7F5c764cBc14f9669B88837ca1490cCa17c31607",
      decimals: 6,
      chainId: 10
    ),
    ERC20TokenConfig(
      id: "optimism-dai",
      assetId: "dai",
      symbol: "DAI",
      name: "Dai",
      contractAddress: "0xda10009cbd5d07dd0cecc66161fc93d7c9000da1",
      decimals: 18,
      chainId: 10
    ),

    // Base
    ERC20TokenConfig(
      id: "base-usdc",
      assetId: "usd-coin",
      symbol: "USDC",
      name: "USD Coin",
      contractAddress: "0x833589fCD6eDb6E08f4c7C32D4f71b54bdA02913",
      decimals: 6,
      chainId: 8453
    ),
    ERC20TokenConfig(
      id: "base-dai",
      assetId: "dai",
      symbol: "DAI",
      name: "Dai",
      contractAddress: "0x50c5725949A6F0c72E6C4a641F24049A917DB0Cb",
      decimals: 18,
      chainId: 8453
    ),

    // Polygon
    ERC20TokenConfig(
      id: "polygon-usdt",
      assetId: "tether",
      symbol: "USDT",
      name: "Tether",
      contractAddress: "0xC2132D05D31c914a87C6611C10748AEb04B58e8F",
      decimals: 6,
      chainId: 137
    ),
    ERC20TokenConfig(
      id: "polygon-usdc",
      assetId: "usd-coin",
      symbol: "USDC",
      name: "USD Coin",
      contractAddress: "0x2791Bca1f2de4661ED88A30C99A7a9449Aa84174",
      decimals: 6,
      chainId: 137
    ),
    ERC20TokenConfig(
      id: "polygon-dai",
      assetId: "dai",
      symbol: "DAI",
      name: "Dai",
      contractAddress: "0x8f3Cf7ad23Cd3CaDbD9735AFf958023239c6A063",
      decimals: 18,
      chainId: 137
    )
  ]
}

struct MarketSummary: Identifiable {
  let id: String
  let name: String
  let symbol: String
  let imageURL: URL?
  let currentPrice: Double
  let priceChangePercentage24H: Double?
  let sparkline: [Double]
  let formattedPrice: String

  var changeText: String {
    guard let change = priceChangePercentage24H else { return "--" }
    let sign = change >= 0 ? "+" : ""
    return "\(sign)\(String(format: "%.2f", change))%"
  }

  var changeColor: Color {
    guard let change = priceChangePercentage24H else { return .gray }
    return change >= 0 ? AppColor.positive : AppColor.negative
  }

  static func placeholder(asset: MarketAsset, formatter: NumberFormatter) -> MarketSummary {
    MarketSummary(
      id: asset.id,
      name: asset.name,
      symbol: asset.symbol,
      imageURL: asset.imageURL,
      currentPrice: 0,
      priceChangePercentage24H: nil,
      sparkline: [],
      formattedPrice: formatter.string(from: NSNumber(value: 0)) ?? "--"
    )
  }
}

enum MarketChartRange: String, CaseIterable, Identifiable {
  case day = "1D"
  case week = "7D"
  case month = "1M"
  case year = "1Y"

  var id: String { rawValue }

  var days: Int {
    switch self {
    case .day:
      return 1
    case .week:
      return 7
    case .month:
      return 30
    case .year:
      return 365
    }
  }

  var label: String {
    rawValue
  }
}

struct ChartKey: Hashable {
  let assetId: String
  let range: MarketChartRange
}

struct MarketChartService {

  func fetchMarketChart(
    assetId: String,
    vsCurrency: String,
    days: Int
  ) async throws -> MarketChartData {
    var components = URLComponents()
    components.scheme = "https"
    components.host = "api.coingecko.com"
    components.path = "/api/v3/coins/\(assetId)/market_chart"
    components.queryItems = [
      URLQueryItem(name: "vs_currency", value: vsCurrency),
      URLQueryItem(name: "days", value: "\(days)")
    ]

    guard let url = components.url else {
      throw MarketChartError.invalidURL
    }

    let (data, response) = try await URLSession.shared.data(from: url)
    guard let httpResponse = response as? HTTPURLResponse,
          200...299 ~= httpResponse.statusCode else {
      throw MarketChartError.invalidResponse
    }

    let decoded = try JSONDecoder().decode(MarketChartResponse.self, from: data)

    let prices = decoded.prices.compactMap { entry -> PricePoint? in
      guard entry.count >= 2 else { return nil }
      let date = Date(timeIntervalSince1970: entry[0] / 1000)
      return PricePoint(date: date, price: entry[1])
    }

    let marketCaps = decoded.marketCaps.compactMap { entry -> ChartPoint? in
      guard entry.count >= 2 else { return nil }
      let date = Date(timeIntervalSince1970: entry[0] / 1000)
      return ChartPoint(date: date, value: entry[1])
    }

    let volumes = decoded.totalVolumes.compactMap { entry -> ChartPoint? in
      guard entry.count >= 2 else { return nil }
      let date = Date(timeIntervalSince1970: entry[0] / 1000)
      return ChartPoint(date: date, value: entry[1])
    }

    return MarketChartData(prices: prices, marketCaps: marketCaps, volumes: volumes)
  }

  func fetchMarketSummaries(
    assetIds: [String],
    vsCurrency: String
  ) async throws -> [MarketSummary] {
    var components = URLComponents()
    components.scheme = "https"
    components.host = "api.coingecko.com"
    components.path = "/api/v3/coins/markets"
    components.queryItems = [
      URLQueryItem(name: "vs_currency", value: vsCurrency),
      URLQueryItem(name: "ids", value: assetIds.joined(separator: ",")),
      URLQueryItem(name: "sparkline", value: "true"),
      URLQueryItem(name: "price_change_percentage", value: "24h")
    ]

    guard let url = components.url else {
      throw MarketChartError.invalidURL
    }

    let (data, response) = try await URLSession.shared.data(from: url)
    guard let httpResponse = response as? HTTPURLResponse,
          200...299 ~= httpResponse.statusCode else {
      throw MarketChartError.invalidResponse
    }

    let decoded = try JSONDecoder().decode([MarketSummaryResponse].self, from: data)
    let formatter = NumberFormatter()
    formatter.numberStyle = .currency
    formatter.currencyCode = vsCurrency.uppercased()
    formatter.maximumFractionDigits = vsCurrency.lowercased() == "krw" ? 0 : 2

    return decoded.map { item in
      MarketSummary(
        id: item.id,
        name: item.name,
        symbol: item.symbol,
        imageURL: URL(string: item.image),
        currentPrice: item.currentPrice,
        priceChangePercentage24H: item.priceChangePercentage24H,
        sparkline: item.sparklineIn7D?.price ?? [],
        formattedPrice: formatter.string(from: NSNumber(value: item.currentPrice)) ?? "--"
      )
    }
  }
}

struct MarketChartResponse: Decodable {
  let prices: [[Double]]
  let marketCaps: [[Double]]
  let totalVolumes: [[Double]]

  enum CodingKeys: String, CodingKey {
    case prices
    case marketCaps = "market_caps"
    case totalVolumes = "total_volumes"
  }
}

struct MarketSummaryResponse: Decodable {
  let id: String
  let symbol: String
  let name: String
  let image: String
  let currentPrice: Double
  let priceChangePercentage24H: Double?
  let sparklineIn7D: SparklineResponse?

  enum CodingKeys: String, CodingKey {
    case id
    case symbol
    case name
    case image
    case currentPrice = "current_price"
    case priceChangePercentage24H = "price_change_percentage_24h"
    case sparklineIn7D = "sparkline_in_7d"
  }
}

struct SparklineResponse: Decodable {
  let price: [Double]
}

enum MarketChartError: Error {
  case invalidURL
  case invalidResponse
}

#Preview {
  MarketChartView()
}

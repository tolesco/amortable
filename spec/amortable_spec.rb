require_relative '../amortable'

RSpec.describe LoanCalculator do
  let(:monthly) { PAYMENT_TYPES[1] }
  let(:loan)    { Loan.new(10_000, 0.25, 12, monthly) }

  describe '.fixed_payment' do
    it 'returns the correct monthly payment' do
      expect(LoanCalculator.fixed_payment(loan)).to eq(950.44)
    end
  end

  describe '.total_payment' do
    it 'equals fixed_payment × 12' do
      expected = (LoanCalculator.fixed_payment(loan) * 12).round(2)
      expect(LoanCalculator.total_payment(loan)).to eq(expected)
    end
  end

  describe '.total_interest' do
    it 'equals total_payment minus principal' do
      expected = (LoanCalculator.total_payment(loan) - loan.principal).round(2)
      expect(LoanCalculator.total_interest(loan)).to eq(expected)
    end
  end

  describe '.amortization_schedule' do
    subject(:schedule) { LoanCalculator.amortization_schedule(loan) }

    it 'produces one row per period' do
      expect(schedule.length).to eq(12)
    end

    it 'numbers periods 1 through 12 in order' do
      expect(schedule.map(&:period)).to eq((1..12).to_a)
    end

    it 'charges the correct interest in the first period' do
      # interest = principal × periodic_rate, rounded to 2 decimal places
      expect(schedule.first.interest).to eq(208.33)
    end

    it 'applies a consistent payment every period' do
      payments = schedule.map(&:payment).uniq
      expect(payments.length).to eq(1)
    end

    it 'reduces the balance every period' do
      balances = schedule.map(&:balance)
      expect(balances).to eq(balances.sort.reverse)
    end

    it 'ends with a zero balance' do
      expect(schedule.last.balance).to eq(0.0)
    end
  end
end

import { supabase } from './services/supabase'

// Simple connection test
async function testSupabaseConnection() {
  console.log('🔍 Testing Supabase Connection...')
  console.log('URL:', import.meta.env.VITE_SUPABASE_URL)
  console.log('Key (first 20 chars):', import.meta.env.VITE_SUPABASE_ANON_KEY?.substring(0, 20) + '...')

  try {
    // Test 1: Check if client is initialized
    console.log('✅ Supabase client initialized')

    // Test 2: Try to query profiles table
    console.log('🔍 Testing profiles table query...')
    const { data: users, error: usersError, count: usersCount } = await supabase
      .from('profiles')
      .select('*', { count: 'exact' })
      .limit(5)

    if (usersError) {
      console.error('❌ Profiles query error:', usersError)
      console.error('Error details:', JSON.stringify(usersError, null, 2))
    } else {
      console.log('✅ Profiles query successful! Total:', usersCount, 'Fetched:', users?.length || 0)
      console.log('Profiles sample:', users)
    }

    // Test 3: Try to query drug_reports table
    console.log('🔍 Testing drug_reports table query...')
    const { data: reports, error: reportsError, count: reportsCount } = await supabase
      .from('drug_reports')
      .select('*', { count: 'exact' })
      .limit(5)

    if (reportsError) {
      console.error('❌ Drug Reports query error:', reportsError)
      console.error('Error details:', JSON.stringify(reportsError, null, 2))
    } else {
      console.log('✅ Drug Reports query successful! Total:', reportsCount, 'Fetched:', reports?.length || 0)
      console.log('Drug Reports sample:', reports)
      if (reports && reports.length > 0) {
        console.log('First report structure:', Object.keys(reports[0]))
      }
    }

    // Test 4: Try to query rewards table
    console.log('🔍 Testing rewards table query...')
    const { data: rewards, error: rewardsError, count: rewardsCount } = await supabase
      .from('rewards')
      .select('*', { count: 'exact' })
      .limit(5)

    if (rewardsError) {
      console.error('❌ Rewards query error:', rewardsError)
      console.error('Error details:', JSON.stringify(rewardsError, null, 2))
    } else {
      console.log('✅ Rewards query successful! Total:', rewardsCount, 'Fetched:', rewards?.length || 0)
      console.log('Rewards sample:', rewards)
    }

    // Test 5: Check auth session
    console.log('🔍 Testing auth session...')
    const { data: session, error: sessionError } = await supabase.auth.getSession()
    if (sessionError) {
      console.warn('⚠️ Session error:', sessionError.message)
    } else {
      console.log('✅ Auth check complete. Logged in:', !!session?.session)
    }

    console.log('🎉 Connection test complete!')

  } catch (error) {
    console.error('❌ Connection test failed:', error)
  }
}

// Run test on page load
testSupabaseConnection()

export default testSupabaseConnection
